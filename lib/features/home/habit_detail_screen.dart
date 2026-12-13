import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

class HabitDetailScreen extends StatefulWidget {
  final Map<String, dynamic>? habit;

  const HabitDetailScreen({
    super.key,
    this.habit,
  });

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> {
  static const Color primary = Color(0xFF72749A);
  static const Color primaryDark = Color(0xFF555775);
  static const Color accent = Color(0xFFF58EAE);
  static const Color success = Color(0xFF72B69A);
  static const Color warning = Color(0xFFE9B76F);
  static const Color danger = Color(0xFFE27F91);

  late DateTime today;
  late DateTime selectedMonth;

  int selectedTab = 0;
  int selectedDay = DateTime.now().day;
  int freezesLeft = 5;

  bool showAllRecords = false;
  bool isTimerRunning = false;
  bool timerFinished = false;

  int timerSeconds = 0;
  int elapsedSeconds = 0;
  int timerGoalMinutes = 30;

  Timer? _timer;

  final Set<String> completedDays = {};
  final Set<String> skippedDays = {};
  final Set<String> frozenDays = {};

  final List<Map<String, dynamic>> notes = [];
  final List<Map<String, dynamic>> records = [];
  final List<Map<String, dynamic>> subtasks = [];

  final List<String> weekdays = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ];

  final List<String> months = [
    'January', 'February', 'March', 'April',
    'May', 'June', 'July', 'August',
    'September', 'October', 'November', 'December',
  ];

  Map<String, dynamic> get habit => widget.habit ?? {};

  String get habitName {
    final value = habit['name']?.toString().trim() ?? '';
    return value.isEmpty ? 'Study Flutter' : value;
  }

  String get category => habit['category']?.toString() ?? 'Learning';

  String get description {
    final value = habit['description']?.toString().trim() ?? '';
    return value.isEmpty
        ? 'Improve your skills and build something new every day.'
        : value;
  }

  String get frequency => habit['frequency']?.toString() ?? 'Daily';

  String get priority => habit['priority']?.toString() ?? 'High';

  String get habitType => habit['type']?.toString() ?? 'timer';

  bool get isTimerHabit =>
      habitType.toLowerCase() == 'timer' ||
      habitType.toLowerCase() == 'focus';

  DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  String dateKey(DateTime date) {
    final d = dateOnly(date);
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  bool isDateCompleted(DateTime date) =>
      completedDays.contains(dateKey(date));

  bool isDateSkipped(DateTime date) =>
      skippedDays.contains(dateKey(date));

  bool isDateFrozen(DateTime date) =>
      frozenDays.contains(dateKey(date));

  Color get pageBackground =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF242433)
          : const Color(0xFFF9F8F6);

  Color get cardColor =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF303044)
          : Colors.white;

  Color get secondaryCard =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF38384E)
          : const Color(0xFFF3F2F6);

  Color get textColor =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFF8F7FB)
          : const Color(0xFF343447);

  Color get mutedColor =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFB9B8CA)
          : const Color(0xFF858497);

  Color get borderColor =>
      Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF49495E)
          : const Color(0xFFE5E3EA);

  int get completedCount => completedDays.length;

  int get currentStreak {
    var streak = 0;
    var date = dateOnly(today);

    if (!isDateCompleted(date) && !isDateFrozen(date)) {
      date = date.subtract(const Duration(days: 1));
    }

    while (isDateCompleted(date) || isDateFrozen(date)) {
      streak++;
      date = date.subtract(const Duration(days: 1));
    }

    return streak;
  }

  int get bestStreak {
    final allActiveDays = <String>{
      ...completedDays,
      ...frozenDays,
    };

    if (allActiveDays.isEmpty) return 0;

    final dates = allActiveDays.map((key) {
      final parts = key.split('-').map(int.parse).toList();
      return DateTime(parts[0], parts[1], parts[2]);
    }).toList()
      ..sort();

    var best = 1;
    var current = 1;

    for (var i = 1; i < dates.length; i++) {
      if (dates[i].difference(dates[i - 1]).inDays == 1) {
        current++;
        best = math.max(best, current);
      } else {
        current = 1;
      }
    }

    return best;
  }

  int get completedThisMonth {
    return completedDays.where((key) {
      final parts = key.split('-').map(int.parse).toList();
      return parts[0] == today.year && parts[1] == today.month;
    }).length;
  }

  int get skippedThisMonth {
    return skippedDays.where((key) {
      final parts = key.split('-').map(int.parse).toList();
      return parts[0] == today.year && parts[1] == today.month;
    }).length;
  }

  int get completedLast30Days {
    var count = 0;
    for (var i = 0; i < 30; i++) {
      if (isDateCompleted(today.subtract(Duration(days: i)))) {
        count++;
      }
    }
    return count;
  }

  int get successRate => ((completedLast30Days / 30) * 100).round();

  int get completedSubtasks =>
      subtasks.where((item) => item['isCompleted'] == true).length;

  int get totalSubtaskMinutes =>
      subtasks.fold<int>(0, (sum, item) {
        final value = item['completedMinutes'];
        return sum + (value is num ? value.toInt() : 0);
      });

  @override
  void initState() {
    super.initState();

    today = dateOnly(DateTime.now());
    selectedMonth = DateTime(today.year, today.month);
    selectedDay = today.day;

    _loadSampleData();
    _loadHabitData();
  }

  void _loadSampleData() {
    final twoDaysAgo = today.subtract(const Duration(days: 2));
    final yesterday = today.subtract(const Duration(days: 1));

    completedDays.add(dateKey(twoDaysAgo));
    completedDays.add(dateKey(yesterday));

    records.addAll([
      {
        'title': 'Habit created',
        'date': today.subtract(const Duration(days: 5)),
        'type': 'Created',
      },
      {
        'title': 'Completed $habitName',
        'date': twoDaysAgo,
        'type': 'Completed',
      },
      {
        'title': 'Completed $habitName',
        'date': yesterday,
        'type': 'Completed',
      },
    ]);
  }

  void _loadHabitData() {
    final initialCompleted = habit['isCompleted'] == true;

    if (initialCompleted) {
      completedDays.add(dateKey(today));
    }

    final rawSubtasks = habit['subtasks'];

    if (rawSubtasks is List) {
      for (final raw in rawSubtasks) {
        if (raw is Map) {
          final item = Map<String, dynamic>.from(raw);
          final minutes = item['completedMinutes'];

          subtasks.add({
            ...item,
            'isCompleted': item['isCompleted'] == true,
            'completedMinutes':
                minutes is num ? minutes.toInt() : 0,
          });
        }
      }
    }

    final goal = habit['goal'];

    if (goal is num && goal > 0) {
      timerGoalMinutes = goal.toInt();
    } else if (goal is String && int.tryParse(goal) != null) {
      timerGoalMinutes = int.parse(goal);
    }

    timerSeconds = timerGoalMinutes * 60;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // ACTIVITY LOGIC

  void _addRecord(String title, String type) {
    records.insert(0, {
      'title': title,
      'date': DateTime.now(),
      'type': type,
    });
  }

  void toggleCompletion() {
    setState(() {
      final key = dateKey(today);

      if (completedDays.contains(key)) {
        completedDays.remove(key);
        _addRecord('Completion removed', 'Updated');
      } else {
        completedDays.add(key);
        skippedDays.remove(key);
        frozenDays.remove(key);
        _addRecord('Completed $habitName', 'Completed');
      }
    });
  }

  void skipToday() {
    setState(() {
      final key = dateKey(today);

      completedDays.remove(key);
      frozenDays.remove(key);
      skippedDays.add(key);

      _addRecord('Skipped $habitName', 'Skipped');
    });
  }

  void _changeDateStatus(DateTime date, String status) {
    final key = dateKey(date);

    setState(() {
      completedDays.remove(key);
      skippedDays.remove(key);
      frozenDays.remove(key);

      if (status == 'Completed') {
        completedDays.add(key);
      } else if (status == 'Skipped') {
        skippedDays.add(key);
      }

      _addRecord(
        status == 'None'
            ? 'Activity status cleared'
            : '$habitName marked $status',
        status,
      );
    });
  }

  void _showDayOptions(DateTime date) {
    final completed = isDateCompleted(date);
    final skipped = isDateSkipped(date);
    final frozen = isDateFrozen(date);

    showModalBottomSheet(
      context: context,
      backgroundColor: cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 15, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: mutedColor.withValues(alpha: .4),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  '${months[date.month - 1]} ${date.day}, ${date.year}',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  completed
                      ? 'Completed'
                      : skipped
                          ? 'Skipped'
                          : frozen
                              ? 'Streak protected'
                              : 'No activity recorded',
                  style: TextStyle(color: mutedColor, fontSize: 12),
                ),
                const SizedBox(height: 18),
                _statusOption(
                  icon: Icons.check_circle_rounded,
                  color: success,
                  title: 'Mark as completed',
                  onTap: () {
                    Navigator.pop(ctx);
                    _changeDateStatus(date, 'Completed');
                  },
                ),
                _statusOption(
                  icon: Icons.skip_next_rounded,
                  color: warning,
                  title: 'Mark as skipped',
                  onTap: () {
                    Navigator.pop(ctx);
                    _changeDateStatus(date, 'Skipped');
                  },
                ),
                _statusOption(
                  icon: Icons.remove_circle_outline_rounded,
                  color: mutedColor,
                  title: 'Clear activity',
                  onTap: () {
                    Navigator.pop(ctx);
                    _changeDateStatus(date, 'None');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _statusOption({
    required IconData icon,
    required Color color,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: color.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Icon(icon, color: color, size: 19),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
      trailing: Icon(Icons.chevron_right_rounded, color: mutedColor),
      onTap: onTap,
    );
  }

  void changeMonth(int amount) {
    setState(() {
      selectedMonth = DateTime(
        selectedMonth.year,
        selectedMonth.month + amount,
      );
      selectedDay = 1;
    });
  }

  // NOTES

  void addNote() {
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: mutedColor.withValues(alpha: .4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Add a note',
                style: TextStyle(
                  color: textColor,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Capture your thoughts, progress or reflections.',
                style: TextStyle(color: mutedColor, fontSize: 12),
              ),
              const SizedBox(height: 17),
              TextField(
                controller: controller,
                maxLines: 4,
                autofocus: true,
                style: TextStyle(color: textColor, fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'What did you learn today?',
                  hintStyle: TextStyle(color: mutedColor),
                  filled: true,
                  fillColor: secondaryCard,
                  contentPadding: const EdgeInsets.all(14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _primaryButton(
                label: 'Save note',
                icon: Icons.check_rounded,
                onTap: () {
                  if (controller.text.trim().isEmpty) return;

                  setState(() {
                    notes.insert(0, {
                      'text': controller.text.trim(),
                      'date': DateTime.now(),
                    });
                    _addRecord('Added a journal note', 'Note');
                  });

                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        );
      },
    ).whenComplete(() => controller.dispose());
  }

  // TIMER

  void startTimer() {
    if (isTimerRunning) return;

    if (timerSeconds <= 0) {
      setState(() {
        timerSeconds = timerGoalMinutes * 60;
        timerFinished = false;
      });
    }

    setState(() => isTimerRunning = true);

    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (timerSeconds <= 1) {
        timer.cancel();

        setState(() {
          timerSeconds = 0;
          elapsedSeconds++;
          isTimerRunning = false;
          timerFinished = true;
        });

        _addRecord('Focus session completed', 'Timer');
        _showTimerFinished();
      } else {
        setState(() {
          timerSeconds--;
          elapsedSeconds++;
        });
      }
    });
  }

  void pauseTimer() {
    _timer?.cancel();
    setState(() => isTimerRunning = false);
  }

  void resetTimer() {
    _timer?.cancel();

    setState(() {
      isTimerRunning = false;
      timerFinished = false;
      timerSeconds = timerGoalMinutes * 60;
      elapsedSeconds = 0;
    });
  }

  void _showTimerFinished() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Focus session completed. Great work!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  // SUBTASKS

  int _getSubtaskMinutes(Map<String, dynamic> item) {
    final possibleValues = [
      item['estimatedMinutes'],
      item['minutes'],
      item['durationMinutes'],
      item['targetMinutes'],
    ];

    for (final value in possibleValues) {
      if (value is num) return value.toInt();

      if (value is String) {
        final parsed = int.tryParse(value);
        if (parsed != null) return parsed;
      }
    }

    return 0;
  }

  void _toggleSubtask(int index) {
    setState(() {
      final item = subtasks[index];
      final wasCompleted = item['isCompleted'] == true;

      if (wasCompleted) {
        item['isCompleted'] = false;
        item['completedMinutes'] = 0;

        _addRecord(
          'Reopened ${item['name'] ?? 'subtask'}',
          'Updated',
        );
      } else {
        item['isCompleted'] = true;
        item['completedMinutes'] = _getSubtaskMinutes(item);

        _addRecord(
          'Completed ${item['name'] ?? 'subtask'}',
          'Subtask',
        );
      }
    });
  }

  // STREAK FREEZE

  void useFreeze() {
    final key = dateKey(today);

    if (freezesLeft <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You have no streak freezes remaining.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (completedDays.contains(key)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Today is already completed. No freeze is needed.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (frozenDays.contains(key)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('A freeze has already been used today.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      freezesLeft--;
      skippedDays.remove(key);
      frozenDays.add(key);

      _addRecord('Streak freeze applied', 'Freeze');
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Streak freeze applied successfully!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void showEditMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Habit editing will be connected next.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // MAIN BUILD

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addNote,
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 3,
        icon: const Icon(Icons.edit_note_rounded),
        label: const Text(
          'Add note',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildTabs(),
            Expanded(
              child: IndexedStack(
                index: selectedTab,
                children: [
                  _buildOverview(),
                  _buildTrends(),
                  _buildRecords(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // HEADER

  Widget _buildHeader() {
    final iconCode = habit['icon'] is int
        ? habit['icon'] as int
        : Icons.auto_awesome_rounded.codePoint;

    final habitColor = habit['color'] is int
        ? Color(habit['color'] as int)
        : primary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 13),
      child: Column(
        children: [
          Row(
            children: [
              _iconButton(
                Icons.arrow_back_rounded,
                () => Navigator.pop(context),
              ),
              const Spacer(),
              _iconButton(Icons.edit_outlined, showEditMessage),
              const SizedBox(width: 7),
              PopupMenuButton<String>(
                color: cardColor,
                icon: Icon(Icons.more_horiz_rounded, color: textColor),
                onSelected: (value) {
                  if (value == 'archive') {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Archive coming soon.')),
                    );
                  }

                  if (value == 'delete') {
                    _confirmDelete();
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'archive',
                    child: Text('Archive habit'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete habit'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 17),
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: habitColor.withValues(alpha: .13),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Center(
                  child: habit['emoji'] != null
                      ? Text(
                          habit['emoji'].toString(),
                          style: const TextStyle(fontSize: 27),
                        )
                      : Icon(
                          IconData(
                            iconCode,
                            fontFamily: 'MaterialIcons',
                          ),
                          color: habitColor,
                          size: 27,
                        ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habitName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.5,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '$category  ·  $frequency',
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              _priorityBadge(),
            ],
          ),
          const SizedBox(height: 16),
          _buildActionButtons(),
        ],
      ),
    );
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardColor,
        title: Text('Delete habit?', style: TextStyle(color: textColor)),
        content: Text(
          'This habit will be removed from this view.',
          style: TextStyle(color: mutedColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: danger)),
          ),
        ],
      ),
    );
  }

  Widget _priorityBadge() {
    final value = priority.toLowerCase();

    final color = value == 'urgent'
        ? danger
        : value == 'high'
            ? accent
            : value == 'medium'
                ? warning
                : const Color(0xFF8CA8C7);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag_rounded, color: color, size: 13),
          const SizedBox(width: 4),
          Text(
            priority,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: SizedBox(
            height: 44,
            child: ElevatedButton.icon(
              onPressed: toggleCompletion,
              icon: Icon(
                isDateCompleted(today)
                    ? Icons.check_circle_rounded
                    : Icons.check_rounded,
                size: 18,
              ),
              label: Text(
                isDateCompleted(today) ? 'Completed' : 'Check off',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isDateCompleted(today) ? success : primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          flex: 2,
          child: SizedBox(
            height: 44,
            child: OutlinedButton.icon(
              onPressed: isDateCompleted(today) ||
                      isDateFrozen(today)
                  ? null
                  : skipToday,
              icon: const Icon(Icons.skip_next_rounded, size: 17),
              label: const Text(
                'Skip',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: mutedColor,
                side: BorderSide(color: borderColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _iconButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: SizedBox(
          width: 39,
          height: 39,
          child: Icon(icon, color: textColor, size: 19),
        ),
      ),
    );
  }

  // TABS

  Widget _buildTabs() {
    const tabs = ['Overview', 'Trends', 'Records'];

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 13),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: secondaryCard,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final active = selectedTab == index;

          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => selectedTab = index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: active ? cardColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: active
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: .04),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : [],
                ),
                alignment: Alignment.center,
                child: Text(
                  tabs[index],
                  style: TextStyle(
                    color: active ? primary : mutedColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // OVERVIEW TAB

  Widget _buildOverview() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTodayCard(),
          const SizedBox(height: 12),
          _buildMomentum(),
          const SizedBox(height: 21),
          _sectionTitle('Your performance', subtitle: 'Overview'),
          const SizedBox(height: 11),
          _buildStatsGrid(),
          const SizedBox(height: 21),
          _sectionTitle('Weekly consistency', subtitle: 'Last 7 days'),
          const SizedBox(height: 12),
          _buildWeeklyConsistency(),
          const SizedBox(height: 21),
          _buildCalendar(),
          const SizedBox(height: 21),
          _buildAbout(),
          const SizedBox(height: 21),
          _buildFreezes(),
        ],
      ),
    );
  }

  Widget _buildTodayCard() {
    final completed = isDateCompleted(today);
    final skipped = isDateSkipped(today);
    final frozen = isDateFrozen(today);

    return _card(
      child: Row(
        children: [
          _smallIcon(
            completed
                ? Icons.check_circle_rounded
                : frozen
                    ? Icons.shield_rounded
                    : Icons.calendar_today_rounded,
            completed ? success : frozen ? primary : primary,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  completed
                      ? 'Completed today'
                      : skipped
                          ? 'Skipped today'
                          : frozen
                              ? 'Streak protected'
                              : 'Due today',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  completed
                      ? 'Your daily commitment is done.'
                      : skipped
                          ? 'You marked today as skipped.'
                          : frozen
                              ? 'Your streak is protected today.'
                              : 'A small step makes a difference.',
                  style: TextStyle(color: mutedColor, fontSize: 10),
                ),
              ],
            ),
          ),
          Text(
            isTimerHabit ? '${timerGoalMinutes} min' : 'Today',
            style: TextStyle(
              color: primary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMomentum() {
    final completed = isDateCompleted(today);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primaryDark, Color(0xFF8587AD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.trending_up_rounded,
              color: Color(0xFFB9E7D1),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Building momentum',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  completed
                      ? 'Great work! You showed up today. Keep your consistency going.'
                      : 'Every small action counts. Show up today and keep building your momentum.',
                  style: const TextStyle(
                    color: Color(0xFFE7E7F1),
                    fontSize: 10,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.72,
      children: [
        _statCard(
          'Current streak',
          '$currentStreak days',
          Icons.local_fire_department_rounded,
          accent,
          'In a row',
        ),
        _statCard(
          'Best streak',
          '$bestStreak days',
          Icons.emoji_events_rounded,
          warning,
          'Personal best',
        ),
        _statCard(
          'Success rate',
          '$successRate%',
          Icons.percent_rounded,
          success,
          'Last 30 days',
        ),
        _statCard(
          'Days skipped',
          '$skippedThisMonth',
          Icons.event_busy_rounded,
          danger,
          'This month',
        ),
      ],
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
    Color color,
    String caption,
  ) {
    return _card(
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const Spacer(),
              Icon(
                Icons.north_east_rounded,
                color: color.withValues(alpha: .7),
                size: 14,
              ),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                caption,
                style: TextStyle(color: mutedColor, fontSize: 8),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyConsistency() {
    final firstDay = today.subtract(Duration(days: today.weekday - 1));

    return _card(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(7, (index) {
          final date = firstDay.add(Duration(days: index));
          final completed = isDateCompleted(date);
          final skipped = isDateSkipped(date);
          final frozen = isDateFrozen(date);
          final current = dateKey(date) == dateKey(today);

          return Column(
            children: [
              Text(
                weekdays[index],
                style: TextStyle(
                  color: mutedColor,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 9),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: completed
                      ? success
                      : frozen
                          ? primary.withValues(alpha: .15)
                          : skipped
                              ? warning.withValues(alpha: .17)
                              : secondaryCard,
                  shape: BoxShape.circle,
                  border: current
                      ? Border.all(color: primary, width: 1.5)
                      : null,
                ),
                child: Icon(
                  completed
                      ? Icons.check_rounded
                      : frozen
                          ? Icons.shield_rounded
                          : skipped
                              ? Icons.close_rounded
                              : Icons.circle_outlined,
                  color: completed
                      ? Colors.white
                      : frozen
                          ? primary
                          : skipped
                              ? warning
                              : mutedColor.withValues(alpha: .45),
                  size: 16,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  // MONTHLY CALENDAR

  Widget _buildCalendar() {
    final year = selectedMonth.year;
    final month = selectedMonth.month;
    final totalDays = DateTime(year, month + 1, 0).day;
    final firstWeekday = DateTime(year, month, 1).weekday;

    return _card(
      padding: const EdgeInsets.all(15),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Monthly overview',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _monthButton(
                Icons.chevron_left_rounded,
                () => changeMonth(-1),
              ),
              const SizedBox(width: 6),
              _monthButton(
                Icons.chevron_right_rounded,
                () => changeMonth(1),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '${months[month - 1]} $year',
              style: TextStyle(
                color: mutedColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 17),
          Row(
            children: weekdays.map((day) {
              return Expanded(
                child: Center(
                  child: Text(
                    day.substring(0, 1),
                    style: TextStyle(
                      color: mutedColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 9),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalDays + firstWeekday - 1,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 5,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              if (index < firstWeekday - 1) {
                return const SizedBox();
              }

              final day = index - firstWeekday + 2;
              final date = DateTime(year, month, day);
              final completed = isDateCompleted(date);
              final skipped = isDateSkipped(date);
              final frozen = isDateFrozen(date);
              final current = dateKey(date) == dateKey(today);
              final selected = selectedDay == day;

              return GestureDetector(
                onTap: () {
                  setState(() => selectedDay = day);
                  _showDayOptions(date);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: completed
                        ? success
                        : frozen
                            ? primary.withValues(alpha: .17)
                            : skipped
                                ? warning.withValues(alpha: .18)
                                : selected
                                    ? primary.withValues(alpha: .12)
                                    : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                    border: current || selected
                        ? Border.all(color: primary, width: 1.3)
                        : null,
                  ),
                  child: frozen
                      ? const Icon(
                          Icons.shield_rounded,
                          color: primary,
                          size: 14,
                        )
                      : Text(
                          '$day',
                          style: TextStyle(
                            color: completed ? Colors.white : textColor,
                            fontSize: 10,
                            fontWeight: current || selected
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                        ),
                ),
              );
            },
          ),
          const SizedBox(height: 15),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              _calendarLegend(success, 'Completed'),
              _calendarLegend(warning, 'Skipped'),
              _calendarLegend(primary, 'Frozen'),
              _calendarLegend(mutedColor.withValues(alpha: .3), 'No activity'),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Tap any date to view or change its activity.',
            style: TextStyle(color: mutedColor, fontSize: 9),
          ),
        ],
      ),
    );
  }

  Widget _calendarLegend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(color: mutedColor, fontSize: 9)),
      ],
    );
  }

  Widget _monthButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: secondaryCard,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: textColor, size: 18),
      ),
    );
  }

  // ABOUT

  Widget _buildAbout() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('About this habit'),
          const SizedBox(height: 12),
          Text(
            description,
            style: TextStyle(
              color: mutedColor,
              fontSize: 11,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 14),
          Divider(color: borderColor),
          const SizedBox(height: 7),
          _infoRow('Category', category),
          _infoRow('Frequency', frequency),
          _infoRow('Priority', priority),
          _infoRow('Habit type', habitType),
          _infoRow('Completed this month', '$completedThisMonth days'),
          _infoRow('Created', 'Sample data'),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Text(label, style: TextStyle(color: mutedColor, fontSize: 10)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: textColor,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // STREAK FREEZES

  Widget _buildFreezes() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primary.withValues(alpha: .18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.shield_rounded, color: primary, size: 22),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Streak freezes',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: .15),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  '$freezesLeft left',
                  style: const TextStyle(
                    color: primary,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            'Protect your streak when life gets busy. A freeze helps preserve your progress for a missed day.',
            style: TextStyle(
              color: mutedColor,
              fontSize: 10,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 13),
          _primaryButton(
            label: 'Use freeze to protect streak',
            icon: Icons.shield_outlined,
            onTap: useFreeze,
          ),
        ],
      ),
    );
  }

  // TRENDS TAB

  Widget _buildTrends() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Your trends', subtitle: 'Performance analytics'),
          const SizedBox(height: 13),
          _buildWeekdayChart(),
          const SizedBox(height: 18),
          _buildWeeklyComparison(),
          const SizedBox(height: 18),
          _buildWeeklyProgress(),
          const SizedBox(height: 18),
          _buildPerformanceChart(),
          const SizedBox(height: 18),
          _buildActivityIntensity(),
          const SizedBox(height: 18),
          _buildHeatmap(),
          const SizedBox(height: 18),
          _buildYearProgress(),
        ],
      ),
    );
  }

  Widget _buildWeekdayChart() {
    final values = List.generate(7, (index) {
      var count = 0;

      for (var i = 0; i < 12; i++) {
        final date = today.subtract(Duration(days: i));
        if (date.weekday == index + 1 && isDateCompleted(date)) {
          count++;
        }
      }

      return count;
    });

    final maxValue = math.max(1, values.reduce(math.max));

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('By weekday', subtitle: 'Last 12 days'),
          const SizedBox(height: 18),
          SizedBox(
            height: 125,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (index) {
                final value = values[index];
                final height = value == 0 ? 5.0 : 72.0 * value / maxValue;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '$value',
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 23,
                      height: height,
                      decoration: BoxDecoration(
                        color: value > 0
                            ? primary.withValues(alpha: .45 + .5 * value / maxValue)
                            : secondaryCard,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      weekdays[index].substring(0, 1),
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyComparison() {
    final thisWeek = _countCompletedInRange(
      today.subtract(Duration(days: today.weekday - 1)),
      today,
    );

    final lastWeekStart =
        today.subtract(Duration(days: today.weekday + 6));
    final lastWeekEnd = lastWeekStart.add(const Duration(days: 6));

    final lastWeek = _countCompletedInRange(lastWeekStart, lastWeekEnd);

    final difference = thisWeek - lastWeek;
    final change = lastWeek == 0
        ? (thisWeek > 0 ? 100 : 0)
        : ((difference / lastWeek) * 100).round();

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('This week vs last', subtitle: 'Weekly comparison'),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _comparisonMetric(
                  'This week',
                  thisWeek,
                  primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _comparisonMetric(
                  'Last week',
                  lastWeek,
                  success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: secondaryCard,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Row(
              children: [
                Icon(
                  difference >= 0
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  color: difference >= 0 ? success : danger,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    difference == 0
                        ? 'Your activity is unchanged from last week.'
                        : difference > 0
                            ? 'You completed $difference more than last week.'
                            : 'You completed ${difference.abs()} fewer than last week.',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${change > 0 ? '+' : ''}$change%',
                  style: TextStyle(
                    color: difference >= 0 ? success : danger,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _comparisonMetric(String title, int value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: secondaryCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: mutedColor, fontSize: 10)),
          const SizedBox(height: 7),
          Text(
            '$value times',
            style: TextStyle(
              color: textColor,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (value / 7).clamp(0.0, 1.0),
              minHeight: 6,
              backgroundColor: borderColor,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ],
      ),
    );
  }

  int _countCompletedInRange(DateTime start, DateTime end) {
    var count = 0;
    var date = dateOnly(start);
    final last = dateOnly(end);

    while (!date.isAfter(last)) {
      if (isDateCompleted(date)) count++;
      date = date.add(const Duration(days: 1));
    }

    return count;
  }

  Widget _buildWeeklyProgress() {
    final values = List.generate(8, (index) {
      final end = today.subtract(Duration(days: index * 7));
      final start = end.subtract(const Duration(days: 6));
      return _countCompletedInRange(start, end);
    }).reversed.toList();

    final maxValue = math.max(1, values.reduce(math.max));

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Weekly progress', subtitle: 'Last 8 weeks'),
          const SizedBox(height: 18),
          SizedBox(
            height: 112,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(8, (index) {
                final value = values[index];
                final height = value == 0 ? 5.0 : 75.0 * value / maxValue;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      '$value',
                      style: TextStyle(color: mutedColor, fontSize: 8),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      width: 20,
                      height: height,
                      decoration: BoxDecoration(
                        color: index == 7 ? success : primary.withValues(alpha: .65),
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'W${index + 1}',
                      style: TextStyle(color: mutedColor, fontSize: 8),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceChart() {
    final values = List.generate(14, (index) {
      final date = today.subtract(Duration(days: 13 - index));
      return isDateCompleted(date) ? 1.0 : 0.0;
    });

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Performance trend', subtitle: 'Last 14 days'),
          const SizedBox(height: 17),
          SizedBox(
            height: 135,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: ['1', '0.5', '0'].map((value) {
                    return Text(
                      value,
                      style: TextStyle(color: mutedColor, fontSize: 9),
                    );
                  }).toList(),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CustomPaint(
                    painter: _LineChartPainter(
                      lineColor: primary,
                      gridColor: borderColor,
                      values: values,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _chartDate(today.subtract(const Duration(days: 13))),
              _chartDate(today.subtract(const Duration(days: 7))),
              _chartDate(today),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chartDate(DateTime date) {
    return Text(
      '${date.month}/${date.day}',
      style: TextStyle(color: mutedColor, fontSize: 9),
    );
  }

  Widget _buildActivityIntensity() {
    final total = completedLast30Days;
    final progress = total / 30;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Activity intensity', subtitle: 'Last 30 days'),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _intensityLegend(success, 'Completed')),
              Expanded(child: _intensityLegend(warning, 'Skipped')),
              Expanded(child: _intensityLegend(mutedColor, 'No activity')),
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: secondaryCard,
              valueColor: const AlwaysStoppedAnimation(success),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$total of 30 days completed',
            style: TextStyle(color: mutedColor, fontSize: 9),
          ),
        ],
      ),
    );
  }

  Widget _intensityLegend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            style: TextStyle(color: mutedColor, fontSize: 9),
          ),
        ),
      ],
    );
  }

  // YEAR HEATMAP

  Widget _buildHeatmap() {
    final start = today.subtract(Duration(days: today.weekday - 1));
    final firstDate = start.subtract(const Duration(days: 364));

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Consistency heatmap', subtitle: 'Your year at a glance'),
          const SizedBox(height: 15),
          SizedBox(
            height: 112,
            child: Row(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: ['M', 'W', 'F'].map((value) {
                    return Text(
                      value,
                      style: TextStyle(color: mutedColor, fontSize: 8),
                    );
                  }).toList(),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GridView.builder(
                    scrollDirection: Axis.horizontal,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      crossAxisSpacing: 3,
                      mainAxisSpacing: 3,
                      childAspectRatio: 1,
                    ),
                    itemCount: 7 * 53,
                    itemBuilder: (context, index) {
                      final date = firstDate.add(Duration(days: index));
                      final completed = isDateCompleted(date);
                      final skipped = isDateSkipped(date);
                      final frozen = isDateFrozen(date);

                      return Container(
                        decoration: BoxDecoration(
                          color: completed
                              ? success
                              : frozen
                                  ? primary
                                  : skipped
                                      ? warning.withValues(alpha: .55)
                                      : secondaryCard,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text('Less', style: TextStyle(color: mutedColor, fontSize: 9)),
              const SizedBox(width: 6),
              ...List.generate(5, (index) {
                return Container(
                  margin: const EdgeInsets.only(left: 4),
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: success.withValues(alpha: .15 + index * .2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                );
              }),
              const SizedBox(width: 6),
              Text('More', style: TextStyle(color: mutedColor, fontSize: 9)),
            ],
          ),
        ],
      ),
    );
  }

  // YEAR PROGRESS

Widget _buildYearProgress() {
  return _card(
    child: Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Colors.transparent,
      ),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        initiallyExpanded: false,
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            Icons.calendar_month_rounded,
            color: primary,
            size: 19,
          ),
        ),
        title: Text(
          'Full year progress',
          style: TextStyle(
            color: textColor,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          '${today.year} · Monthly completion overview',
          style: TextStyle(
            color: mutedColor,
            fontSize: 10,
          ),
        ),
        trailing: Icon(
          Icons.keyboard_arrow_down_rounded,
          color: mutedColor,
          size: 22,
        ),
        children: [
          const SizedBox(height: 12),

          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.35,
            children: List.generate(12, (index) {
              final month = index + 1;
              final isFuture = month > today.month;

              final completed = completedDays.where((key) {
                final parts = key.split('-').map(int.parse).toList();

                return parts[0] == today.year &&
                    parts[1] == month;
              }).length;

              final possibleDays = month == today.month
                  ? today.day
                  : DateTime(today.year, month + 1, 0).day;

              final progress = isFuture || possibleDays == 0
                  ? 0.0
                  : (completed / possibleDays).clamp(0.0, 1.0);

              final active = month == today.month;

              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: secondaryCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: active ? primary : borderColor,
                    width: active ? 1.2 : 0.6,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          months[index].substring(0, 3),
                          style: TextStyle(
                            color: textColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (active)
                          Icon(
                            Icons.circle,
                            size: 6,
                            color: primary,
                          ),
                      ],
                    ),
                    const SizedBox(height: 9),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 5,
                        backgroundColor: borderColor,
                        valueColor: AlwaysStoppedAnimation(
                          isFuture ? mutedColor : success,
                        ),
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      isFuture ? 'Upcoming' : '$completed days',
                      style: TextStyle(
                        color: mutedColor,
                        fontSize: 8,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: success,
                size: 13,
              ),
              const SizedBox(width: 5),
              Text(
                'Completed days',
                style: TextStyle(
                  color: mutedColor,
                  fontSize: 9,
                ),
              ),
              const Spacer(),
              Text(
                '${completedDays.where((key) {
                  final parts = key.split('-').map(int.parse).toList();
                  return parts[0] == today.year;
                }).length} days this year',
                style: TextStyle(
                  color: textColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
  // RECORDS TAB

  Widget _buildRecords() {
    final visibleRecords =
        showAllRecords ? records : records.take(6).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Your activity', subtitle: '${records.length} records'),
          const SizedBox(height: 13),
          _buildRecordSummary(),
          const SizedBox(height: 20),
          if (isTimerHabit) ...[
            _buildTimerCard(),
            const SizedBox(height: 20),
          ],
          _buildSubtasks(),
          const SizedBox(height: 20),
          _buildNotesList(),
          const SizedBox(height: 20),
          _sectionTitle('Recent logs', subtitle: 'Activity history'),
          const SizedBox(height: 12),
          if (visibleRecords.isEmpty)
            _card(
              child: _emptyState(
                Icons.history_rounded,
                'No activity yet',
                'Your habit activity will appear here.',
              ),
            )
          else
            _buildRecordsList(visibleRecords),
          if (records.length > 6)
            Center(
              child: TextButton(
                onPressed: () => setState(
                  () => showAllRecords = !showAllRecords,
                ),
                child: Text(
                  showAllRecords ? 'Show less' : 'See all records',
                  style: const TextStyle(
                    color: primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildRecordSummary() {
    final completedRecords =
        records.where((item) => item['type'] == 'Completed').length;
    final skippedRecords =
        records.where((item) => item['type'] == 'Skipped').length;

    return _card(
      child: Column(
        children: [
          _recordSummaryRow(
            Icons.check_circle_rounded,
            success,
            'Completed',
            '$completedRecords',
          ),
          Divider(color: borderColor, height: 22),
          _recordSummaryRow(
            Icons.skip_next_rounded,
            warning,
            'Skipped',
            '$skippedRecords',
          ),
          Divider(color: borderColor, height: 22),
          _recordSummaryRow(
            Icons.note_alt_rounded,
            primary,
            'Notes',
            '${notes.length}',
          ),
          Divider(color: borderColor, height: 22),
          _recordSummaryRow(
            Icons.checklist_rounded,
            accent,
            'Subtasks',
            '$completedSubtasks / ${subtasks.length}',
          ),
        ],
      ),
    );
  }

  Widget _recordSummaryRow(
    IconData icon,
    Color color,
    String label,
    String value,
  ) {
    return Row(
      children: [
        Icon(icon, color: color, size: 19),
        const SizedBox(width: 10),
        Text(label, style: TextStyle(color: mutedColor, fontSize: 11)),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            color: textColor,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  // TIMER CARD

  Widget _buildTimerCard() {
    final totalSeconds = timerGoalMinutes * 60;
    final progress = totalSeconds == 0
        ? 0.0
        : (1 - timerSeconds / totalSeconds).clamp(0.0, 1.0);

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Focus timer', subtitle: 'Stay in the zone'),
          const SizedBox(height: 20),
          Center(
            child: SizedBox(
              width: 175,
              height: 175,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 9,
                      strokeCap: StrokeCap.round,
                      backgroundColor: secondaryCard,
                      valueColor: const AlwaysStoppedAnimation(primary),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        timerFinished ? 'Completed' : 'FOCUS TIME',
                        style: TextStyle(
                          color: mutedColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        _formatDuration(timerSeconds),
                        style: TextStyle(
                          color: textColor,
                          fontSize: 31,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '$timerGoalMinutes min goal',
                        style: TextStyle(color: mutedColor, fontSize: 10),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _primaryButton(
                  label: isTimerRunning ? 'Pause' : 'Start focus',
                  icon: isTimerRunning
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  onTap: isTimerRunning ? pauseTimer : startTimer,
                ),
              ),
              const SizedBox(width: 9),
              _iconButton(Icons.refresh_rounded, resetTimer),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Icon(Icons.timer_outlined, color: mutedColor, size: 15),
              const SizedBox(width: 6),
              Text(
                'Elapsed: ${_formatDuration(elapsedSeconds)}',
                style: TextStyle(color: mutedColor, fontSize: 10),
              ),
              const Spacer(),
              Text(
                isTimerRunning
                    ? 'Running'
                    : timerFinished
                        ? 'Session complete'
                        : 'Ready',
                style: TextStyle(
                  color: isTimerRunning ? success : mutedColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // SUBTASKS CARD

  Widget _buildSubtasks() {
    final total = subtasks.length;
    final progress = total == 0 ? 0.0 : completedSubtasks / total;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _sectionTitle(
                  'Subtasks',
                  subtitle: '$completedSubtasks / $total done',
                  icon: Icons.checklist_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          if (subtasks.isEmpty)
            _emptyState(
              Icons.playlist_add_rounded,
              'No subtasks yet',
              'Your smaller steps will appear here.',
            )
          else
            ...List.generate(subtasks.length, (index) {
              final item = subtasks[index];
              final isDone = item['isCompleted'] == true;
              final title =
                  item['name']?.toString() ?? 'Subtask ${index + 1}';
              final subtitle =
                  item['description']?.toString() ?? '';

              return Padding(
                padding: const EdgeInsets.only(bottom: 11),
                child: InkWell(
                  onTap: () => _toggleSubtask(index),
                  borderRadius: BorderRadius.circular(10),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 23,
                        height: 23,
                        decoration: BoxDecoration(
                          color: isDone ? success : Colors.transparent,
                          border: Border.all(
                            color: isDone ? success : borderColor,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: isDone
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 16,
                              )
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                color: isDone ? mutedColor : textColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                decoration: isDone
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            if (subtitle.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: mutedColor,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Text(
                        item['frequency']?.toString() ?? 'Daily',
                        style: TextStyle(color: mutedColor, fontSize: 8),
                      ),
                    ],
                  ),
                ),
              );
            }),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: secondaryCard,
              valueColor: const AlwaysStoppedAnimation(success),
            ),
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Text(
                '$completedSubtasks / $total completed',
                style: TextStyle(color: mutedColor, fontSize: 9),
              ),
              const Spacer(),
              if (isTimerHabit)
                Text(
                  '$totalSubtaskMinutes min logged',
                  style: TextStyle(
                    color: primary,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // NOTES LIST

  Widget _buildNotesList() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            'Journal notes',
            subtitle: '${notes.length} notes',
            icon: Icons.menu_book_rounded,
          ),
          const SizedBox(height: 13),
          if (notes.isEmpty)
            _emptyState(
              Icons.note_add_outlined,
              'No notes yet',
              'Keep track of your thoughts and reflections.',
            )
          else
            ...notes.take(3).map((note) {
              final date = note['date'] as DateTime;

              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 9),
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: secondaryCard,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note['text'].toString(),
                      style: TextStyle(
                        color: textColor,
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      _formatDate(date),
                      style: TextStyle(color: mutedColor, fontSize: 9),
                    ),
                  ],
                ),
              );
            }),
          InkWell(
            onTap: addNote,
            child: const Row(
              children: [
                Icon(Icons.add_rounded, color: primary, size: 16),
                SizedBox(width: 5),
                Text(
                  'Add a reflection',
                  style: TextStyle(
                    color: primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // RECORDS LIST

  Widget _buildRecordsList(List<Map<String, dynamic>> items) {
    return _card(
      child: Column(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final date = item['date'] as DateTime;
          final type = item['type']?.toString() ?? '';

          final color = type == 'Completed'
              ? success
              : type == 'Skipped'
                  ? warning
                  : type == 'Freeze'
                      ? primary
                      : type == 'Note'
                          ? accent
                          : mutedColor;

          final icon = type == 'Completed'
              ? Icons.check_circle_rounded
              : type == 'Skipped'
                  ? Icons.skip_next_rounded
                  : type == 'Freeze'
                      ? Icons.shield_rounded
                      : type == 'Note'
                          ? Icons.note_alt_rounded
                          : type == 'Created'
                              ? Icons.add_circle_outline_rounded
                              : Icons.history_rounded;

          return Padding(
            padding: EdgeInsets.only(
              bottom: index == items.length - 1 ? 0 : 15,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 17),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['title'].toString(),
                        style: TextStyle(
                          color: textColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDate(date),
                        style: TextStyle(color: mutedColor, fontSize: 9),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}',
                  style: TextStyle(color: mutedColor, fontSize: 9),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${weekdays[date.weekday - 1]}, ${months[date.month - 1].substring(0, 3)} ${date.day}';
  }

  // REUSABLE UI

  Widget _sectionTitle(
    String title, {
    String? subtitle,
    IconData? icon,
  }) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, color: primary, size: 17),
          const SizedBox(width: 7),
        ],
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: textColor,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle,
            style: TextStyle(
              color: mutedColor,
              fontSize: 9,
              fontWeight: FontWeight.w500,
            ),
          ),
      ],
    );
  }

  Widget _card({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(14),
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor.withValues(alpha: .65)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .025),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _smallIcon(IconData icon, Color color) {
    return Container(
      width: 39,
      height: 39,
      decoration: BoxDecoration(
        color: color.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }

  Widget _emptyState(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 17),
        child: Column(
          children: [
            Container(
              width: 43,
              height: 43,
              decoration: BoxDecoration(
                color: secondaryCard,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: mutedColor, size: 21),
            ),
            const SizedBox(height: 9),
            Text(
              title,
              style: TextStyle(
                color: textColor,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: mutedColor, fontSize: 9),
            ),
          ],
        ),
      ),
    );
  }

  Widget _primaryButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 43,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 17),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
        ),
      ),
    );
  }
}

// CUSTOM LINE CHART

class _LineChartPainter extends CustomPainter {
  final Color lineColor;
  final Color gridColor;
  final List<double> values;

  _LineChartPainter({
    required this.lineColor,
    required this.gridColor,
    required this.values,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = .7;

    for (int i = 0; i < 3; i++) {
      final y = size.height * i / 2;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    if (values.length < 2) return;

    final path = Path();

    for (int i = 0; i < values.length; i++) {
      final x = size.width * i / (values.length - 1);
      final y = size.height * (1 - values[i].clamp(0.0, 1.0));

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: .20),
          lineColor.withValues(alpha: .01),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, linePaint);

    final lastX = size.width;
    final lastY = size.height * (1 - values.last.clamp(0.0, 1.0));

    canvas.drawCircle(
      Offset(lastX, lastY),
      4,
      Paint()..color = lineColor,
    );

    canvas.drawCircle(
      Offset(lastX, lastY),
      7,
      Paint()
        ..color = lineColor.withValues(alpha: .15)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) {
    return oldDelegate.values != values ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.gridColor != gridColor;
  }
}