
import 'dart:async';
import 'package:flutter/material.dart';

// ============================================================
// MODELS
// ============================================================

class RoutineTask {
  String id;
  String name;
  String description;
  int duration;
  Color color;
  bool completed;
  bool isHabit;

  RoutineTask({
    required this.id,
    required this.name,
    this.description = '',
    this.duration = 60,
    this.color = const Color(0xFF9270C7),
    this.completed = false,
    this.isHabit = false,
  });

  String get formattedDuration {
    final hours = duration ~/ 3600;
    final minutes = (duration % 3600) ~/ 60;
    final seconds = duration % 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    }
    return '${minutes}m ${seconds}s';
  }
}

class Routine {
  String id;
  String name;
  String description;
  String category;
  Color color;
  IconData icon;
  String priority;
  String frequency;
  TimeOfDay startTime;
  TimeOfDay endTime;
  bool reminders;
  List<int> days;
  List<RoutineTask> tasks;
  int streak;
  int perfectDays;

  Routine({
    required this.id,
    required this.name,
    this.description = '',
    this.category = 'Routine',
    this.color = const Color(0xFF9270C7),
    this.icon = Icons.wb_sunny_rounded,
    this.priority = 'None',
    this.frequency = 'Daily',
    this.startTime = const TimeOfDay(hour: 7, minute: 0),
    this.endTime = const TimeOfDay(hour: 8, minute: 0),
    this.reminders = true,
    this.days = const [1, 2, 3, 4, 5, 6, 7],
    this.tasks = const [],
    this.streak = 1,
    this.perfectDays = 1,
  });

  int get totalDuration =>
      tasks.fold(0, (sum, task) => sum + task.duration);

  int get completedCount =>
      tasks.where((task) => task.completed).length;

  double get progress =>
      tasks.isEmpty ? 0 : completedCount / tasks.length;
}

// ============================================================
// EXPLORE SCREEN
// ============================================================

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  int _tab = 0;
  DateTime _selectedDate = DateTime.now();
  DateTime _month = DateTime.now();
  String _filter = 'All';

  late List<Routine> _routines;

  Color get primary => Theme.of(context).colorScheme.primary;
  Color get text => Theme.of(context).colorScheme.onSurface;
  Color get muted => Theme.of(context).colorScheme.onSurfaceVariant;
  Color get surface => Theme.of(context).colorScheme.surface;
  Color get background => Theme.of(context).scaffoldBackgroundColor;

  @override
  void initState() {
    super.initState();

    _routines = [
      Routine(
        id: '1',
        name: 'Morning Kickstart',
        description: 'A simple routine to start your day right.',
        color: const Color(0xFF9270C7),
        icon: Icons.wb_sunny_rounded,
        streak: 1,
        tasks: [
          RoutineTask(
            id: '1',
            name: 'Make the Bed',
            duration: 60,
            color: const Color(0xFF9270C7),
            completed: true,
          ),
          RoutineTask(
            id: '2',
            name: 'Stretch',
            duration: 300,
            color: const Color(0xFFE5A0B5),
            completed: true,
          ),
          RoutineTask(
            id: '3',
            name: 'Meditation',
            duration: 600,
            color: const Color(0xFF74A995),
            completed: true,
          ),
        ],
      ),
      Routine(
        id: '2',
        name: 'Evening Reset',
        description: 'Relax and prepare for tomorrow.',
        color: const Color(0xFF70A6C9),
        icon: Icons.nightlight_round,
        startTime: const TimeOfDay(hour: 20, minute: 0),
        endTime: const TimeOfDay(hour: 21, minute: 0),
        tasks: [
          RoutineTask(
            id: '4',
            name: 'Review the day',
            duration: 300,
            color: const Color(0xFF70A6C9),
          ),
          RoutineTask(
            id: '5',
            name: 'Read a book',
            duration: 900,
            color: const Color(0xFFE5A0B5),
          ),
        ],
      ),
    ];
  }

  Future<void> _openRoutine(Routine routine) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RoutineDetailScreen(
          routine: routine,
          onChanged: () => setState(() {}),
          onDelete: () {
            setState(() => _routines.removeWhere(
              (item) => item.id == routine.id,
            ));
          },
          onEdit: () async {
            final result = await Navigator.push<Routine>(
              context,
              MaterialPageRoute(
                builder: (_) => EditRoutineScreen(
                  routine: routine,
                ),
              ),
            );

            if (result != null && mounted) {
              setState(() {
                final index = _routines.indexWhere(
                  (item) => item.id == result.id,
                );
                if (index != -1) _routines[index] = result;
              });
            }
          },
        ),
      ),
    );

    if (mounted) setState(() {});
  }

  Future<void> _createRoutine() async {
    final result = await Navigator.push<Routine>(
      context,
      MaterialPageRoute(
        builder: (_) => const EditRoutineScreen(),
      ),
    );

    if (result != null && mounted) {
      setState(() => _routines.insert(0, result));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            _header(),
            _tabs(),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: [
                  _routinesTab(),
                  _calendarTab(),
                  _tracksTab(),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createRoutine,
        backgroundColor: primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 15, 15, 13),
      child: Row(
        children: [
          Text(
            'Explore',
            style: TextStyle(
              color: text,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {
              setState(() {});
            },
            icon: Icon(Icons.grid_view_rounded, color: muted),
          ),
          IconButton(
            onPressed: _createRoutine,
            icon: Icon(Icons.add_rounded, color: primary),
          ),
          IconButton(
            onPressed: () {
              showModalBottomSheet(
                context: context,
                showDragHandle: true,
                builder: (_) => _HistorySheet(),
              );
            },
            icon: Icon(Icons.history_rounded, color: muted),
          ),
        ],
      ),
    );
  }

  Widget _tabs() {
    final tabs = ['Routines', 'Calendar', 'Tracks'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final selected = _tab == index;

          return Expanded(
            child: InkWell(
              onTap: () => setState(() => _tab = index),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: selected ? primary : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                ),
                child: Text(
                  tabs[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? primary : muted,
                    fontSize: 13,
                    fontWeight: selected
                        ? FontWeight.w800
                        : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _routinesTab() {
    final filtered = _routines.where((routine) {
      return _filter == 'All' || routine.priority == _filter;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 90),
      children: [
        Row(
          children: [
            Text(
              'Your Routines',
              style: TextStyle(
                color: text,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            DropdownButton<String>(
              value: _filter,
              underline: const SizedBox(),
              style: TextStyle(color: muted, fontSize: 12),
              items: ['All', 'High', 'Medium', 'Low', 'None']
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(value),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _filter = value);
              },
            ),
          ],
        ),
        const SizedBox(height: 13),
        _activityHeatmap(),
        const SizedBox(height: 22),
        Row(
          children: [
            Text(
              "Today's Progress",
              style: TextStyle(
                color: text,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            const Spacer(),
            Text(
              '${_routines.fold<int>(0, (sum, r) => sum + r.completedCount)} / '
              '${_routines.fold<int>(0, (sum, r) => sum + r.tasks.length)} completed',
              style: TextStyle(color: primary, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: _routines.fold<int>(
                      0,
                      (sum, r) => sum + r.tasks.length,
                    ) ==
                    0
                ? 0
                : _routines.fold<int>(
                      0,
                      (sum, r) => sum + r.completedCount,
                    ) /
                    _routines.fold<int>(
                      0,
                      (sum, r) => sum + r.tasks.length,
                    ),
            minHeight: 8,
            backgroundColor: primary.withValues(alpha: .12),
          ),
        ),
        const SizedBox(height: 22),
        if (filtered.isEmpty)
          _emptyState('No routines found', 'Create a new routine to get started.')
        else
          ...filtered.map((routine) => Padding(
                padding: const EdgeInsets.only(bottom: 13),
                child: _routineCard(routine),
              )),
      ],
    );
  }

  Widget _routineCard(Routine routine) {
    return InkWell(
      onTap: () => _openRoutine(routine),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Theme.of(context).dividerColor.withValues(alpha: .35),
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: routine.color.withValues(alpha: .15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(routine.icon, color: routine.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        routine.name,
                        style: TextStyle(
                          color: text,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${routine.tasks.length} tasks · ${routine.streak}d streak',
                        style: TextStyle(color: muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: muted),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: List.generate(7, (index) {
                final done = index == 1 || index == 2 || index == 4;
                return Expanded(
                  child: Container(
                    height: 7,
                    margin: const EdgeInsets.only(right: 4),
                    decoration: BoxDecoration(
                      color: done
                          ? routine.color
                          : routine.color.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  '${(routine.progress * 100).round()}% completed',
                  style: TextStyle(
                    color: routine.color,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Text(
                  '${routine.completedCount}/${routine.tasks.length}',
                  style: TextStyle(color: muted, fontSize: 11),
                ),
                const SizedBox(width: 9),
                Icon(Icons.play_circle_fill_rounded,
                    color: routine.color, size: 23),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _activityHeatmap() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: .3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Activity',
                style: TextStyle(
                  color: text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text('Last 7 days', style: TextStyle(color: muted, fontSize: 11)),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: List.generate(28, (index) {
              final intensity = (index * 7 + 3) % 5;
              final colors = [
                primary.withValues(alpha: .07),
                primary.withValues(alpha: .18),
                primary.withValues(alpha: .35),
                primary.withValues(alpha: .60),
                primary,
              ];

              return Expanded(
                child: Container(
                  height: 19,
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: colors[intensity],
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          Row(
            children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                .map((day) => Expanded(
                      child: Text(
                        day,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: muted, fontSize: 9),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _calendarTab() {
    final first = DateTime(_month.year, _month.month, 1);
    final days = DateTime(_month.year, _month.month + 1, 0).day;
    final offset = first.weekday % 7;

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Row(
          children: [
            Text(
              '${_month.year == _selectedDate.year ? _weekday(_selectedDate.weekday) : _month.year}',
              style: TextStyle(
                color: text,
                fontWeight: FontWeight.w800,
                fontSize: 17,
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: () => setState(() {
                _month = DateTime(_month.year, _month.month - 1);
              }),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Text(
              '${_monthName(_month.month)} ${_month.year}',
              style: TextStyle(
                color: text,
                fontWeight: FontWeight.w800,
              ),
            ),
            IconButton(
              onPressed: () => setState(() {
                _month = DateTime(_month.year, _month.month + 1);
              }),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Row(
          children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
              .map((day) => Expanded(
                    child: Center(
                      child: Text(day,
                          style: TextStyle(color: muted, fontSize: 11)),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: offset + days,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 9,
            crossAxisSpacing: 5,
          ),
          itemBuilder: (context, index) {
            if (index < offset) return const SizedBox();

            final day = index - offset + 1;
            final selected = _selectedDate.day == day &&
                _selectedDate.month == _month.month &&
                _selectedDate.year == _month.year;

            return InkWell(
              onTap: () => setState(() {
                _selectedDate = DateTime(_month.year, _month.month, day);
              }),
              borderRadius: BorderRadius.circular(30),
              child: Container(
                decoration: BoxDecoration(
                  color: selected ? primary : Colors.transparent,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$day',
                    style: TextStyle(
                      color: selected ? Colors.white : text,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 28),
        Text(
          'Scheduled Routines',
          style: TextStyle(
            color: text,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        ..._routines.map((routine) => ListTile(
              onTap: () => _openRoutine(routine),
              contentPadding: const EdgeInsets.symmetric(vertical: 5),
              leading: CircleAvatar(
                backgroundColor: routine.color.withValues(alpha: .15),
                child: Icon(routine.icon, color: routine.color),
              ),
              title: Text(
                routine.name,
                style: TextStyle(color: text, fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${routine.startTime.format(context)} · ${routine.tasks.length} tasks',
                style: TextStyle(color: muted, fontSize: 11),
              ),
              trailing: Icon(Icons.chevron_right_rounded, color: muted),
            )),
      ],
    );
  }

  Widget _tracksTab() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: primary.withValues(alpha: .10),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_monthName(_month.month)} ${_month.year}',
                style: TextStyle(
                  color: text,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${_selectedDate.day}',
                style: TextStyle(
                  color: primary,
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                _weekday(_selectedDate.weekday),
                style: TextStyle(color: muted),
              ),
              const SizedBox(height: 15),
              _trackMiniCalendar(),
            ],
          ),
        ),
        const SizedBox(height: 27),
        Text(
          'Curated Tracks',
          style: TextStyle(
            color: text,
            fontWeight: FontWeight.w800,
            fontSize: 17,
          ),
        ),
        const SizedBox(height: 13),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Theme.of(context).dividerColor.withValues(alpha: .3),
            ),
          ),
          child: Column(
            children: [
              Icon(Icons.auto_awesome_rounded, color: primary, size: 38),
              const SizedBox(height: 14),
              Text(
                'Coming Soon',
                style: TextStyle(
                  color: text,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Expert-designed habit sequences are coming soon to level up your game.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted, height: 1.5, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _trackMiniCalendar() {
    final days = DateTime(_month.year, _month.month + 1, 0).day;

    return Wrap(
      spacing: 8,
      runSpacing: 9,
      children: List.generate(days, (index) {
        final day = index + 1;
        final selected = day == _selectedDate.day;

        return InkWell(
          onTap: () => setState(() {
            _selectedDate = DateTime(_month.year, _month.month, day);
          }),
          child: Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? primary : surface,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$day',
              style: TextStyle(
                color: selected ? Colors.white : text,
                fontSize: 11,
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _emptyState(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 50),
      child: Column(
        children: [
          Icon(Icons.event_note_rounded, size: 45, color: muted),
          const SizedBox(height: 12),
          Text(title,
              style: TextStyle(color: text, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          Text(subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 12)),
        ],
      ),
    );
  }

  String _monthName(int month) => [
        'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'
      ][month - 1];

  String _weekday(int day) => [
        'Monday', 'Tuesday', 'Wednesday', 'Thursday',
        'Friday', 'Saturday', 'Sunday'
      ][day - 1];
}

class _HistorySheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.history_rounded, size: 35),
            const SizedBox(height: 12),
            const Text(
              'Routine History',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your routine activity history will appear here.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// ROUTINE DETAIL SCREEN
// ============================================================

class RoutineDetailScreen extends StatefulWidget {
  final Routine routine;
  final VoidCallback onChanged;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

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
  int _activeTask = 0;

  Routine get routine => widget.routine;
  Color get text => Theme.of(context).colorScheme.onSurface;
  Color get muted => Theme.of(context).colorScheme.onSurfaceVariant;
  Color get primary => Theme.of(context).colorScheme.primary;

  void _startTimer() {
    if (routine.tasks.isEmpty) return;

    if (_remaining <= 0) {
      _remaining = routine.tasks[_activeTask].duration;
    }

    _timer?.cancel();
    setState(() => _running = true);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining > 0) {
        setState(() => _remaining--);
      } else {
        timer.cancel();
        setState(() {
          _running = false;
          routine.tasks[_activeTask].completed = true;
          if (_activeTask < routine.tasks.length - 1) {
            _activeTask++;
            _remaining = routine.tasks[_activeTask].duration;
          }
        });
        widget.onChanged();
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() => _running = false);
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _remaining = 0;
      _activeTask = 0;
    });
  }

  String _clock(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Routine Detail'),
        actions: [
          IconButton(
            onPressed: widget.onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Delete Routine?'),
                  content: const Text(
                    'This routine will be removed from your list.',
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
            },
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: routine.color.withValues(alpha: .15),
                child: Icon(
                  routine.icon,
                  color: routine.color,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  routine.name,
                  style: TextStyle(
                    color: text,
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _sectionCard(
            'Scheduled Today',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '${(routine.progress * 100).round()}%',
                      style: TextStyle(
                        color: routine.color,
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${routine.completedCount}/${routine.tasks.length} completed',
                      style: TextStyle(color: muted, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LinearProgressIndicator(
                  value: routine.progress,
                  minHeight: 7,
                  color: routine.color,
                  backgroundColor: routine.color.withValues(alpha: .12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 13),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: routine.color.withValues(alpha: .10),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Fresh Start. Small steps count. Try completing just one item in this block today.',
              style: TextStyle(
                color: text,
                fontSize: 12,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 20),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.55,
            children: [
              _statCard('Streak', '${routine.streak}', Icons.local_fire_department_rounded),
              _statCard('Consistency', '14%', Icons.trending_up_rounded),
              _statCard('Perfect Days', '${routine.perfectDays}', Icons.star_rounded),
              _statCard('7 Days Total Execution', '7 Days', Icons.calendar_month_rounded),
            ],
          ),
          const SizedBox(height: 20),
          _sectionCard(
            'Execution Block',
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Total: ${routine.totalDuration ~/ 60} m ${routine.totalDuration % 60} s',
                        style: TextStyle(color: muted, fontSize: 12),
                      ),
                    ),
                    if (_running)
                      Text(
                        _clock(_remaining),
                        style: TextStyle(
                          color: routine.color,
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                      ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: _running ? _pauseTimer : _startTimer,
                      icon: Icon(
                        _running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                        size: 18,
                      ),
                      label: Text(_running ? 'Pause' : 'Start'),
                    ),
                    if (_running || _remaining > 0)
                      IconButton(
                        onPressed: _stopTimer,
                        icon: const Icon(Icons.stop_rounded),
                      ),
                  ],
                ),
                const Divider(height: 25),
                ...List.generate(routine.tasks.length, (index) {
                  final task = routine.tasks[index];

                  return CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: task.completed,
                    activeColor: routine.color,
                    onChanged: (value) {
                      setState(() => task.completed = value ?? false);
                      widget.onChanged();
                    },
                    title: Text(
                      task.name,
                      style: TextStyle(
                        color: text,
                        fontSize: 13,
                        decoration: task.completed
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Text(
                      task.formattedDuration,
                      style: TextStyle(color: muted, fontSize: 11),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 15),
          _sectionCard(
            'Weekly Consistency',
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: ['S', 'M', 'T', 'W', 'T', 'F', 'S'].map((day) {
                final done = day == 'T';
                return Column(
                  children: [
                    Text(day, style: TextStyle(color: muted, fontSize: 11)),
                    const SizedBox(height: 8),
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: done
                          ? routine.color
                          : routine.color.withValues(alpha: .12),
                      child: done
                          ? const Icon(Icons.check, size: 15, color: Colors.white)
                          : const SizedBox(),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 15),
          _sectionCard(
            'Weekly Progress',
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(8, (index) {
                final height = [35.0, 48.0, 65.0, 43.0, 72.0, 57.0, 82.0, 62.0][index];
                return Column(
                  children: [
                    Container(
                      width: 20,
                      height: height,
                      decoration: BoxDecoration(
                        color: routine.color.withValues(alpha: .3 + index * .08),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('W${8 - index}',
                        style: TextStyle(color: muted, fontSize: 9)),
                  ],
                );
              }),
            ),
          ),
          const SizedBox(height: 15),
          _sectionCard(
            'Activity Intensity',
            Wrap(
              spacing: 15,
              children: [
                _legend(routine.color, 'Completed'),
                _legend(Colors.amber, 'Use Freeze'),
                _legend(Colors.redAccent, 'Broken'),
              ],
            ),
          ),
          const SizedBox(height: 15),
          _sectionCard(
            'Monthly Overview',
            Column(
              children: [
                Text(
                  '${_monthName(DateTime.now().month)} ${DateTime.now().year}',
                  style: TextStyle(color: text, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 13),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: List.generate(31, (index) {
                    final day = index + 1;
                    return Container(
                      width: 31,
                      height: 31,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: day == DateTime.now().day
                            ? routine.color
                            : routine.color.withValues(alpha: .09),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$day',
                        style: TextStyle(
                          color: day == DateTime.now().day ? Colors.white : text,
                          fontSize: 10,
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 13),
                Text(
                  'Tap any day to mark completion (Pro feature)',
                  style: TextStyle(color: muted, fontSize: 10),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          _sectionCard(
            'Consistency Heatmap',
            _heatmap(),
          ),
          const SizedBox(height: 15),
          _sectionCard(
            'Routine Momentum',
            _momentum(),
          ),
          const SizedBox(height: 15),
          _sectionCard(
            'Performance Trend',
            _performanceBars(),
          ),
          const SizedBox(height: 15),
          _sectionCard(
            'About',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Category: ${routine.category}',
                    style: TextStyle(color: text, fontSize: 12)),
                const SizedBox(height: 7),
                Text(routine.description,
                    style: TextStyle(color: muted, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _journal,
            icon: const Icon(Icons.book_outlined),
            label: const Text('Log Journal'),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(String title, Widget child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: .3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: text,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: .3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: routine.color, size: 20),
          Text(
            value,
            style: TextStyle(
              color: text,
              fontWeight: FontWeight.w900,
              fontSize: 21,
            ),
          ),
          Text(title, style: TextStyle(color: muted, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _legend(Color color, String title) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(radius: 5, backgroundColor: color),
        const SizedBox(width: 5),
        Text(title, style: TextStyle(color: muted, fontSize: 10)),
      ],
    );
  }

  Widget _heatmap() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: List.generate(84, (index) {
            return Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: routine.color.withValues(
                  alpha: .1 + ((index * 13) % 8) * .1,
                ),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
        const SizedBox(height: 9),
        Text('Less  ▪ ▪ ▪ ▪  More',
            style: TextStyle(color: muted, fontSize: 10)),
      ],
    );
  }

  Widget _momentum() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(12, (index) {
        return Column(
          children: [
            Container(
              width: 12,
              height: 40 + (index * 11 % 38),
              decoration: BoxDecoration(
                color: routine.color.withValues(alpha: .3 + (index % 5) * .13),
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'][index],
              style: TextStyle(color: muted, fontSize: 8),
            ),
          ],
        );
      }),
    );
  }

  Widget _performanceBars() {
    return SizedBox(
      height: 110,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(14, (index) {
          return Container(
            width: 12,
            height: 20 + (index * 19 % 75),
            decoration: BoxDecoration(
              color: routine.color.withValues(alpha: .35 + (index % 4) * .15),
              borderRadius: BorderRadius.circular(4),
            ),
          );
        }),
      ),
    );
  }

  void _journal() {
    int mood = 2;
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                10,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Routine Journal',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(5, (index) {
                      const emojis = ['😞', '😕', '😐', '🙂', '😁'];
                      return IconButton(
                        onPressed: () => setSheetState(() => mood = index),
                        icon: Text(
                          emojis[index],
                          style: TextStyle(fontSize: mood == index ? 32 : 25),
                        ),
                      );
                    }),
                  ),
                  TextField(
                    controller: controller,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'How did this routine block go?',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Save'),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _monthName(int month) => [
        'January', 'February', 'March', 'April', 'May', 'June',
        'July', 'August', 'September', 'October', 'November', 'December'
      ][month - 1];
}

// ============================================================
// EDIT ROUTINE SCREEN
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

  late List<RoutineTask> _tasks;
  late List<int> _days;

  String _frequency = 'Daily';
  String _priority = 'None';
  bool _reminders = true;
  bool _advanced = false;
  Color _color = const Color(0xFF9270C7);
  IconData _icon = Icons.wb_sunny_rounded;

  final _colors = const [
    Color(0xFF9270C7),
    Color(0xFFE5A0B5),
    Color(0xFF70A6C9),
    Color(0xFF74A995),
    Color(0xFFE6AE66),
    Color(0xFFDB7777),
  ];

  Color get text => Theme.of(context).colorScheme.onSurface;
  Color get muted => Theme.of(context).colorScheme.onSurfaceVariant;

  @override
  void initState() {
    super.initState();

    final routine = widget.routine;

    _name = TextEditingController(text: routine?.name ?? '');
    _description = TextEditingController(text: routine?.description ?? '');
    _tasks = routine?.tasks
            .map((task) => RoutineTask(
                  id: task.id,
                  name: task.name,
                  description: task.description,
                  duration: task.duration,
                  color: task.color,
                  completed: task.completed,
                  isHabit: task.isHabit,
                ))
            .toList() ??
        [];
    _days = List<int>.from(routine?.days ?? [1, 2, 3, 4, 5, 6, 7]);
    _frequency = routine?.frequency ?? 'Daily';
    _priority = routine?.priority ?? 'None';
    _reminders = routine?.reminders ?? true;
    _color = routine?.color ?? _colors.first;
    _icon = routine?.icon ?? Icons.wb_sunny_rounded;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _addTask({bool habit = false}) async {
    if (habit) {
      final selected = await showModalBottomSheet<List<String>>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => const SelectHabitsSheet(),
      );

      if (selected != null) {
        setState(() {
          for (final name in selected) {
            _tasks.add(
              RoutineTask(
                id: DateTime.now().microsecondsSinceEpoch.toString(),
                name: name,
                duration: 300,
                color: _color,
                isHabit: true,
              ),
            );
          }
        });
      }
      return;
    }

    final task = await Navigator.push<RoutineTask>(
      context,
      MaterialPageRoute(builder: (_) => const AddTaskScreen()),
    );

    if (task != null) setState(() => _tasks.add(task));
  }

  Future<void> _editTask(int index) async {
    final task = await Navigator.push<RoutineTask>(
      context,
      MaterialPageRoute(
        builder: (_) => AddTaskScreen(task: _tasks[index]),
      ),
    );

    if (task != null) setState(() => _tasks[index] = task);
  }

  void _save() {
    if (_name.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a routine name.')),
      );
      return;
    }

    final old = widget.routine;

    Navigator.pop(
      context,
      Routine(
        id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: _name.text.trim(),
        description: _description.text.trim(),
        color: _color,
        icon: _icon,
        priority: _priority,
        frequency: _frequency,
        reminders: _reminders,
        days: _days,
        tasks: _tasks,
        streak: old?.streak ?? 0,
        perfectDays: old?.perfectDays ?? 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _tasks.fold<int>(
      0,
      (sum, task) => sum + task.duration,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.routine == null ? 'Create Routine' : 'Edit Routine'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
        children: [
          _heading('The Basics'),
          const SizedBox(height: 12),
          TextField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'Routine Name',
              hintText: 'e.g. Morning Kickstart',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _description,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Description',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _timeButton('Start Time', const TimeOfDay(hour: 7, minute: 0)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _timeButton('End Time', const TimeOfDay(hour: 8, minute: 0)),
              ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Auto-add reminders for routine start/end times',
                style: TextStyle(color: text, fontSize: 12)),
            value: _reminders,
            onChanged: (value) => setState(() => _reminders = value),
          ),
          const SizedBox(height: 22),
          _heading('Schedule'),
          const SizedBox(height: 12),
          Text('How often does this routine repeat?',
              style: TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 10),
          _chips(['Daily', 'Weekly', 'Monthly'], _frequency, (value) {
            setState(() => _frequency = value);
          }),
          const SizedBox(height: 13),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final day = index + 1;
              final labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
              final selected = _days.contains(day);

              return InkWell(
                onTap: () => setState(() {
                  selected ? _days.remove(day) : _days.add(day);
                }),
                child: CircleAvatar(
                  radius: 19,
                  backgroundColor: selected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Text(
                    labels[index],
                    style: TextStyle(
                      color: selected ? Colors.white : text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 25),
          Row(
            children: [
              Expanded(child: _heading('Routine Steps')),
              Text(
                '${_tasks.where((t) => !t.isHabit).length} tasks · '
                '${_tasks.where((t) => t.isHabit).length} habits',
                style: TextStyle(color: muted, fontSize: 10),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            'Add tasks and habits in the order you want to perform them.',
            style: TextStyle(color: muted, fontSize: 11),
          ),
          const SizedBox(height: 12),
          ...List.generate(_tasks.length, (index) {
            final task = _tasks[index];

            return Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Theme.of(context).dividerColor.withValues(alpha: .3),
                ),
              ),
              child: Row(
                children: [
                  Column(
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: index == 0
                            ? null
                            : () => setState(() {
                                  final item = _tasks.removeAt(index);
                                  _tasks.insert(index - 1, item);
                                }),
                        icon: const Icon(Icons.keyboard_arrow_up_rounded),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: index == _tasks.length - 1
                            ? null
                            : () => setState(() {
                                  final item = _tasks.removeAt(index);
                                  _tasks.insert(index + 1, item);
                                }),
                        icon: const Icon(Icons.keyboard_arrow_down_rounded),
                      ),
                    ],
                  ),
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: task.color.withValues(alpha: .15),
                    child: Icon(
                      task.isHabit ? Icons.repeat_rounded : Icons.task_alt_rounded,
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
                        Text(task.formattedDuration,
                            style: TextStyle(color: muted, fontSize: 10)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _editTask(index),
                    icon: const Icon(Icons.edit_outlined, size: 19),
                  ),
                  IconButton(
                    onPressed: () => setState(() => _tasks.removeAt(index)),
                    icon: const Icon(Icons.delete_outline_rounded, size: 19),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _addTask(),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Task'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _addTask(habit: true),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Habit'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          InkWell(
            onTap: () => setState(() => _advanced = !_advanced),
            child: Row(
              children: [
                Icon(Icons.tune_rounded, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    _advanced ? 'Hide Advanced Settings' : 'Show Advanced Settings',
                    style: TextStyle(color: text, fontWeight: FontWeight.w800),
                  ),
                ),
                Icon(
                  _advanced ? Icons.expand_less : Icons.expand_more,
                  color: muted,
                ),
              ],
            ),
          ),
          if (_advanced) ...[
            const SizedBox(height: 18),
            _heading('Identity'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: _color.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: _color,
                    child: Icon(_icon, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _name.text.isEmpty ? 'Your Routine' : _name.text,
                      style: TextStyle(color: text, fontWeight: FontWeight.w800),
                    ),
                  ),
                  IconButton(
                    onPressed: _chooseIcon,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 13),
            Text('Theme Color', style: TextStyle(color: muted, fontSize: 12)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              children: _colors.map((color) {
                return InkWell(
                  onTap: () => setState(() => _color = color),
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: color,
                    child: _color == color
                        ? const Icon(Icons.check, color: Colors.white, size: 17)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            _heading('Priority'),
            const SizedBox(height: 10),
            _chips(['None', 'Low', 'Medium', 'High'], _priority, (value) {
              setState(() => _priority = value);
            }),
            const SizedBox(height: 20),
            _heading('Advanced Reminders'),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Dynamic reminders will be connected later.'),
                  ),
                );
              },
              icon: const Icon(Icons.notifications_active_outlined),
              label: const Text('Schedule Dynamic Reminder'),
            ),
          ],
          const SizedBox(height: 22),
          _heading('Your Routine Summary'),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'This is ${_name.text.isEmpty ? 'your routine' : _name.text}, '
              'which groups ${_tasks.where((t) => t.isHabit).length} habits. '
              'It is set to run on a $_frequency basis. '
              '${_reminders ? 'Routine reminders are enabled.' : 'No reminders are currently set.'} '
              'Total duration: ${total ~/ 60}m ${total % 60}s.',
              style: TextStyle(color: muted, height: 1.5, fontSize: 12),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
          child: SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: _save,
              child: Text(widget.routine == null ? 'Create Routine' : 'Update Routine'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _heading(String title) {
    return Text(
      title,
      style: TextStyle(color: text, fontWeight: FontWeight.w800, fontSize: 15),
    );
  }

  Widget _chips(
    List<String> values,
    String selected,
    ValueChanged<String> onChanged,
  ) {
    return Wrap(
      spacing: 7,
      children: values.map((value) {
        return ChoiceChip(
          label: Text(value),
          selected: selected == value,
          onSelected: (_) => onChanged(value),
        );
      }).toList(),
    );
  }

  Widget _timeButton(String label, TimeOfDay initial) {
    return OutlinedButton(
      onPressed: () async {
        final time = await showTimePicker(
          context: context,
          initialTime: initial,
        );
        if (time != null) setState(() {});
      },
      child: Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 10)),
          Text(initial.format(context)),
        ],
      ),
    );
  }

  void _chooseIcon() {
    final icons = [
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
    ];

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Wrap(
          spacing: 16,
          runSpacing: 16,
          children: icons.map((icon) {
            return IconButton.filledTonal(
              onPressed: () {
                setState(() => _icon = icon);
                Navigator.pop(context);
              },
              icon: Icon(icon),
            );
          }).toList(),
        ),
      ),
    );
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
  int _minutes = 1;
  int _seconds = 0;

  Color _color = const Color(0xFF9270C7);

  final _colors = const [
    Color(0xFF9270C7),
    Color(0xFFE5A0B5),
    Color(0xFF70A6C9),
    Color(0xFF74A995),
    Color(0xFFE6AE66),
    Color(0xFFDB7777),
  ];

  Color get text => Theme.of(context).colorScheme.onSurface;

  @override
  void initState() {
    super.initState();
    final task = widget.task;

    _name = TextEditingController(text: task?.name ?? '');
    _description = TextEditingController(text: task?.description ?? '');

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
        leadingWidth: 85,
        title: const Text('Add Task'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Add'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Task Name',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _name,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Enter task name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 25),
          const Text(
            'Task Color',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 13,
            children: _colors.map((color) {
              return InkWell(
                onTap: () => setState(() => _color = color),
                child: CircleAvatar(
                  radius: 19,
                  backgroundColor: color,
                  child: _color == color
                      ? const Icon(Icons.check, color: Colors.white)
                      : null,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 28),
          const Text(
            'Duration',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _numberPicker('Hr', _hours, (v) => _hours = v, 23)),
              const SizedBox(width: 9),
              Expanded(child: _numberPicker('Min', _minutes, (v) => _minutes = v, 59)),
              const SizedBox(width: 9),
              Expanded(child: _numberPicker('Sec', _seconds, (v) => _seconds = v, 59)),
            ],
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                const Text('Total Time'),
                const Spacer(),
                Text(
                  '${total ~/ 3600} h ${(total % 3600) ~/ 60} m ${total % 60} s',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'Description (Optional)',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _description,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Add a short description...',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _numberPicker(
    String label,
    int value,
    ValueChanged<int> onChanged,
    int max,
  ) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 7),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  setState(() => onChanged(value > 0 ? value - 1 : 0));
                },
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text(
                '$value',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () {
                  setState(() => onChanged(value < max ? value + 1 : max));
                },
                icon: const Icon(Icons.add_circle_outline),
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

    Navigator.pop(
      context,
      RoutineTask(
        id: widget.task?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        name: _name.text.trim(),
        description: _description.text.trim(),
        duration: _hours * 3600 + _minutes * 60 + _seconds,
        color: _color,
        completed: widget.task?.completed ?? false,
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * .78,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: Row(
                children: [
                  Text(
                    'Select Habits',
                    style: TextStyle(
                      color: text,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${_selected.length} selected',
                    style: TextStyle(color: primary, fontSize: 12),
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
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Text(
                              entry.key,
                              style: TextStyle(
                                color: text,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              '(${entry.value.length})',
                              style: TextStyle(color: muted, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      ...entry.value.map((habit) {
                        final selected = _selected.contains(habit);

                        return CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: selected,
                          activeColor: primary,
                          title: Text(
                            habit,
                            style: TextStyle(color: text, fontSize: 13),
                          ),
                          secondary: Icon(
                            Icons.self_improvement_rounded,
                            color: primary,
                          ),
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                _selected.add(habit);
                              } else {
                                _selected.remove(habit);
                              }
                            });
                          },
                        );
                      }),
                    ],
                  );
                }).toList(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 15),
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
                      onPressed: () => Navigator.pop(
                        context,
                        _selected.toList(),
                      ),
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
