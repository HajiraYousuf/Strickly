
import 'package:flutter/material.dart';
import 'package:strickly/features/analytics/analytics_screen.dart';
import 'package:strickly/features/explore/explore_screen.dart';
import 'package:strickly/features/goals/goals_screen.dart';
import 'package:strickly/features/journal/journal_screen.dart';
import 'package:strickly/features/settings/settings_screen.dart';
import 'package:strickly/features/todos/todos_screen.dart';

import '../../app/theme/app_colors.dart';
import 'create_habit_screen.dart';
import 'habit_detail_screen.dart';

enum HabitLayout { list, grid, detail }

class HomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;

  const HomeScreen({
    super.key,
    required this.onToggleTheme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  HabitLayout _layout = HabitLayout.list;

  String _selectedCategory = 'All';
  String _selectedPriority = 'All';

  bool _showFilters = false;
  bool _showCompleted = false;

  int _bottomIndex = 0;

  final List<Map<String, dynamic>> habits = [
    {
      'name': 'Drink Water',
      'description': 'Stay hydrated throughout the day.',
      'type': 'counter',
      'category': 'Health',
      'priority': 'Medium',
      'current': 5,
      'goal': 8,
      'unit': 'glasses',
      'icon': Icons.water_drop_rounded,
      'color': const Color(0xFF3987D8),
      'streak': 12,
      'weekly': [true, true, false, true, true, false, false],
      'completed': false,
    },
    {
      'name': 'Study',
      'description': 'Focus on learning and improving.',
      'type': 'timer',
      'category': 'Study',
      'priority': 'High',
      'current': 25,
      'goal': 30,
      'unit': 'min',
      'icon': Icons.menu_book_rounded,
      'color': const Color(0xFF19A58B),
      'streak': 8,
      'weekly': [true, true, true, false, true, false, false],
      'completed': false,
    },
    {
      'name': 'Read Books',
      'description': 'Read a few pages every day.',
      'type': 'timer',
      'category': 'Study',
      'priority': 'Medium',
      'current': 20,
      'goal': 30,
      'unit': 'min',
      'icon': Icons.auto_stories_rounded,
      'color': const Color(0xFF9872D9),
      'streak': 5,
      'weekly': [true, false, true, true, false, false, false],
      'completed': false,
    },
    {
      'name': 'Morning Exercise',
      'description': 'Move your body and stay active.',
      'type': 'checkOff',
      'category': 'Health',
      'priority': 'High',
      'current': 0,
      'goal': 1,
      'unit': 'session',
      'icon': Icons.fitness_center_rounded,
      'color': const Color(0xFFE28B69),
      'streak': 4,
      'weekly': [true, true, false, true, false, false, false],
      'completed': false,
    },
    {
      'name': 'Meditation',
      'description': 'Take a moment to relax.',
      'type': 'timer',
      'category': 'Mindfulness',
      'priority': 'Low',
      'current': 10,
      'goal': 15,
      'unit': 'min',
      'icon': Icons.spa_rounded,
      'color': const Color(0xFF5E9C83),
      'streak': 6,
      'weekly': [true, true, true, true, false, false, false],
      'completed': false,
    },
    {
      'name': 'Chia Seed with Water',
      'description': 'A healthy morning routine.',
      'type': 'counter',
      'category': 'Health',
      'priority': 'Low',
      'current': 1,
      'goal': 1,
      'unit': 'cup',
      'icon': Icons.local_drink_rounded,
      'color': const Color(0xFFB58B55),
      'streak': 3,
      'weekly': [true, true, false, true, false, false, false],
      'completed': false,
    },
  ];

  Color get _background => Theme.of(context).scaffoldBackgroundColor;

  Color get _surface => Theme.of(context).cardColor;

  Color get _text => Theme.of(context).colorScheme.onSurface;

  Color get _muted => Theme.of(context).colorScheme.onSurfaceVariant;

  Color get _border => Theme.of(context).dividerColor.withValues(alpha: 0.45);

  bool get _dark => Theme.of(context).brightness == Brightness.dark;

  List<Map<String, dynamic>> get _filteredHabits {
    return habits.where((habit) {
      final categoryMatch = _selectedCategory == 'All' ||
          habit['category'] == _selectedCategory;

      final priorityMatch = _selectedPriority == 'All' ||
          habit['priority'] == _selectedPriority;

      return categoryMatch && priorityMatch;
    }).toList();
  }

  List<Map<String, dynamic>> get _remainingHabits {
    return _filteredHabits.where((h) => !_isCompleted(h)).toList();
  }

  List<Map<String, dynamic>> get _completedHabits {
    return _filteredHabits.where(_isCompleted).toList();
  }

  bool _isCompleted(Map<String, dynamic> habit) {
    if (habit['completed'] == true) return true;

    final goal = (habit['goal'] as num?)?.toDouble() ?? 1;
    final current = (habit['current'] as num?)?.toDouble() ?? 0;

    return goal > 0 && current >= goal;
  }

  double _progress(Map<String, dynamic> habit) {
    final goal = (habit['goal'] as num?)?.toDouble() ?? 1;
    final current = (habit['current'] as num?)?.toDouble() ?? 0;

    if (goal <= 0) return 0;

    return (current / goal).clamp(0.0, 1.0);
  }

  void _changeLayout() {
    setState(() {
      switch (_layout) {
        case HabitLayout.list:
          _layout = HabitLayout.grid;
          break;
        case HabitLayout.grid:
          _layout = HabitLayout.detail;
          break;
        case HabitLayout.detail:
          _layout = HabitLayout.list;
          break;
      }
    });
  }

  IconData get _layoutIcon {
    switch (_layout) {
      case HabitLayout.list:
        return Icons.grid_view_rounded;
      case HabitLayout.grid:
        return Icons.view_agenda_rounded;
      case HabitLayout.detail:
        return Icons.view_list_rounded;
    }
  }

  Future<void> _addHabit() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => const CreateHabitScreen(),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      habits.insert(0, result);
    });
  }

  void _openHabit(Map<String, dynamic> habit) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HabitDetailScreen(habit: habit),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _toggleHabit(Map<String, dynamic> habit) {
    setState(() {
      final done = !_isCompleted(habit);

      habit['completed'] = done;
      habit['current'] = done
          ? habit['goal']
          : 0;
    });
  }

  void _changeCounter(Map<String, dynamic> habit, int amount) {
    setState(() {
      final current = (habit['current'] as num?)?.toInt() ?? 0;
      final goal = (habit['goal'] as num?)?.toInt() ?? 1;

      final updated = (current + amount).clamp(0, goal);

      habit['current'] = updated;
      habit['completed'] = updated >= goal;
    });
  }

  void _resetHabit(Map<String, dynamic> habit) {
    setState(() {
      habit['current'] = 0;
      habit['completed'] = false;
    });
  }

  void _showMoreMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _surface,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.workspace_premium_rounded),
                title: const Text('Upgrade to Premium'),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: const Icon(Icons.book_outlined),
                title: const Text('Journal'),
                onTap: () {
                  Navigator.pop(context); // Xir menu-ga
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const JournalScreen(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings_outlined),
                title: const Text('Settings'),
               onTap: () {
                  Navigator.pop(context); // Xir menu-ga
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SettingsScreen(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: Icon(
                  _dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                ),
                title: Text(_dark ? 'Light mode' : 'Dark mode'),
                onTap: () {
                  Navigator.pop(context);
                  widget.onToggleTheme();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildTopBar(),

           Expanded(
            child: _bottomIndex == 0
                ? _buildHomeContent()
                : _bottomIndex == 1
                    ? const TodoScreen()
                    : _bottomIndex == 2
                        ? const GoalsScreen()
                        : const AnalyticsScreen(),
          ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      child: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: _text,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Center(
              child: Text(
                'S',
                style: TextStyle(
                  color: _background,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),

          const SizedBox(width: 10),

          Text(
            'Strickly',
            style: TextStyle(
              color: _text,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),

          const SizedBox(width: 10),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 9,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFFFB84D).withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  color: Color(0xFFFFA629),
                  size: 15,
                ),
                SizedBox(width: 3),
                Text(
                  '12',
                  style: TextStyle(
                    color: Color(0xFFFFA629),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

          _topIcon(
            icon: _layoutIcon,
            onTap: _changeLayout,
          ),

          const SizedBox(width: 7),

          _topIcon(
            icon: Icons.add_rounded,
            onTap: _addHabit,
          ),

          const SizedBox(width: 7),

          _topIcon(
            icon: Icons.more_horiz_rounded,
            onTap: _showMoreMenu,
            notification: true,
          ),
        ],
      ),
    );
  }

  Widget _topIcon({
    required IconData icon,
    required VoidCallback onTap,
    bool notification = false,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: onTap,
      child: Container(
        width: 39,
        height: 39,
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: _border),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: 20, color: _text),
            if (notification)
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE75D66),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent() {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _buildGreeting(),
              const SizedBox(height: 20),
              _buildOverallProgress(),
              const SizedBox(height: 22),
              _buildSectionHeader(),
              const SizedBox(height: 12),

              if (_showFilters) ...[
                _buildFilters(),
                const SizedBox(height: 15),
              ],

              if (_remainingHabits.isEmpty)
                _buildEmptyState()
              else
                _buildRemainingSection(),

              if (_completedHabits.isNotEmpty) ...[
                const SizedBox(height: 20),
                _buildCompletedHeader(),
                if (_showCompleted) ...[
                  const SizedBox(height: 12),
                  ..._completedHabits.map(
                    (habit) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _buildHabitCard(habit),
                    ),
                  ),
                ],
              ],
            ]),
          ),
        ),
      ],
    );
  }

  Widget _buildGreeting() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Good afternoon 👋',
          style: TextStyle(
            color: _muted,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Make today count.',
          style: TextStyle(
            color: _text,
            fontSize: 25,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Small steps lead to big changes.',
          style: TextStyle(
            color: _muted,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildOverallProgress() {
    final total = _filteredHabits.length;
    final completed = _completedHabits.length;

    final progress = total == 0 ? 0.0 : completed / total;

    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _dark
              ? const [
                  Color(0xFF233A55),
                  Color(0xFF182A40),
                ]
              : const [
                  Color(0xFF263F5B),
                  Color(0xFF385978),
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                color: Color(0xFFFFD18A),
                size: 19,
              ),
              const SizedBox(width: 8),
              const Text(
                'DAILY PROGRESS',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const Spacer(),
              Text(
                '$completed/$total',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 35,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1.5,
                ),
              ),
              const Spacer(),
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  'Keep going!',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.18),
              valueColor: const AlwaysStoppedAnimation(
                Color(0xFFFFC778),
              ),
            ),
          ),

          const SizedBox(height: 13),

          Row(
            children: [
              _progressStat(
                Icons.check_circle_outline_rounded,
                '$completed completed',
              ),
              const SizedBox(width: 17),
              _progressStat(
                Icons.hourglass_bottom_rounded,
                '${total - completed} remaining',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _progressStat(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.white70),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader() {
    return Row(
      children: [
        Text(
          'My Habits',
          style: TextStyle(
            color: _text,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const Spacer(),

        InkWell(
          onTap: () {
            setState(() {
              _showFilters = !_showFilters;
            });
          },
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: _showFilters
                  ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.12)
                  : _surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _border),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.tune_rounded,
                  size: 16,
                  color: _showFilters
                      ? Theme.of(context).colorScheme.primary
                      : _muted,
                ),
                const SizedBox(width: 6),
                Text(
                  'Filter',
                  style: TextStyle(
                    color: _text,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (_selectedCategory != 'All' ||
                    _selectedPriority != 'All') ...[
                  const SizedBox(width: 5),
                  const CircleAvatar(
                    radius: 3,
                    backgroundColor: Color(0xFFE69B48),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _filterTitle('CATEGORY'),
          const SizedBox(height: 9),
          _buildChoiceChips(
            ['All', 'Health', 'Study', 'Mindfulness'],
            _selectedCategory,
            (value) => setState(() => _selectedCategory = value),
          ),
          const SizedBox(height: 15),
          _filterTitle('PRIORITY'),
          const SizedBox(height: 9),
          _buildChoiceChips(
            ['All', 'High', 'Medium', 'Low'],
            _selectedPriority,
            (value) => setState(() => _selectedPriority = value),
          ),
        ],
      ),
    );
  }

  Widget _filterTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: _muted,
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 1,
      ),
    );
  }

  Widget _buildChoiceChips(
    List<String> choices,
    String selected,
    ValueChanged<String> onSelected,
  ) {
    return Wrap(
      spacing: 7,
      runSpacing: 7,
      children: choices.map((choice) {
        final active = selected == choice;

        return InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => onSelected(choice),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: active
                  ? Theme.of(context).colorScheme.primary
                  : _background,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: active
                    ? Theme.of(context).colorScheme.primary
                    : _border,
              ),
            ),
            child: Text(
              choice,
              style: TextStyle(
                color: active ? Colors.white : _muted,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRemainingSection() {
    if (_layout == HabitLayout.grid) {
      return _buildGrid();
    }

    return Column(
      children: _remainingHabits.map((habit) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 11),
          child: _buildHabitCard(habit),
        );
      }).toList(),
    );
  }

  Widget _buildGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _remainingHabits.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 11,
        crossAxisSpacing: 11,
        mainAxisExtent: 220,
      ),
      itemBuilder: (context, index) {
        return _buildGridCard(_remainingHabits[index]);
      },
    );
  }

  Widget _buildHabitCard(Map<String, dynamic> habit) {
    if (_layout == HabitLayout.detail) {
      return _buildDetailCard(habit);
    }

    return _buildListCard(habit);
  }

  Widget _buildListCard(Map<String, dynamic> habit) {
    final color = habit['color'] as Color;
    final progress = _progress(habit);
    final type = habit['type'] as String;

    return InkWell(
      onTap: () => _openHabit(habit),
      borderRadius: BorderRadius.circular(19),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: _border),
          boxShadow: [
            if (!_dark)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                _habitIcon(habit, size: 43),
                const SizedBox(width: 11),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit['name'],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _text,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            habit['category'],
                            style: TextStyle(
                              color: _muted,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Container(
                            width: 3,
                            height: 3,
                            decoration: BoxDecoration(
                              color: _muted,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 12,
                            color: const Color(0xFFE6A044),
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${habit['streak']} day streak',
                            style: TextStyle(
                              color: _muted,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                _priorityBadge(habit['priority']),
              ],
            ),

            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: Text(
                    _metaSummary(habit),
                    style: TextStyle(
                      color: _muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: color.withValues(alpha: 0.12),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),

            const SizedBox(height: 13),

            Row(
              children: [
                Expanded(child: _buildWeekDots(habit)),
                _buildHabitActions(habit, type),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridCard(Map<String, dynamic> habit) {
    final color = habit['color'] as Color;
    final progress = _progress(habit);
    final done = _isCompleted(habit);

    return InkWell(
      onTap: () => _openHabit(habit),
      borderRadius: BorderRadius.circular(19),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: _border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _habitIcon(habit, size: 39),
                const Spacer(),
                InkWell(
                  onTap: () => _resetHabit(habit),
                  child: Icon(
                    Icons.refresh_rounded,
                    color: _muted,
                    size: 17,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              habit['name'],
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _text,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              habit['category'],
              style: TextStyle(color: _muted, fontSize: 10),
            ),

            const Spacer(),

            Row(
              children: [
                Text(
                  _metaSummary(habit),
                  style: TextStyle(
                    color: _muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '${(progress * 100).round()}%',
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 7),

            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 5,
                backgroundColor: color.withValues(alpha: 0.13),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Expanded(child: _buildWeekDots(habit)),
                InkWell(
                  onTap: () => _toggleHabit(habit),
                  child: Icon(
                    done
                        ? Icons.check_circle_rounded
                        : Icons.circle_outlined,
                    color: done ? color : _muted,
                    size: 22,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailCard(Map<String, dynamic> habit) {
    final color = habit['color'] as Color;
    final progress = _progress(habit);

    return InkWell(
      onTap: () => _openHabit(habit),
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: _surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: _border),
        ),
        child: Row(
          children: [
            _habitIcon(habit, size: 38),
            const SizedBox(width: 11),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit['name'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _text,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Text(
                        _metaSummary(habit),
                        style: TextStyle(
                          color: _muted,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Icon(
                        Icons.local_fire_department_rounded,
                        color: const Color(0xFFE6A044),
                        size: 12,
                      ),
                      Text(
                        '${habit['streak']}',
                        style: TextStyle(color: _muted, fontSize: 10),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 4,
                      backgroundColor: color.withValues(alpha: 0.13),
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),
            _buildSmallAction(habit),
          ],
        ),
      ),
    );
  }

  Widget _habitIcon(
    Map<String, dynamic> habit, {
    double size = 43,
  }) {
    final color = habit['color'] as Color;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: _dark ? 0.19 : 0.12),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(
        habit['icon'] as IconData,
        color: color,
        size: size * 0.49,
      ),
    );
  }

  Widget _priorityBadge(String priority) {
    Color color;

    switch (priority) {
      case 'High':
        color = const Color(0xFFE27669);
        break;
      case 'Medium':
        color = const Color(0xFFD6A04D);
        break;
      default:
        color = const Color(0xFF60A68B);
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        priority,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  String _metaSummary(Map<String, dynamic> habit) {
    final type = habit['type'];
    final current = habit['current'];
    final goal = habit['goal'];
    final unit = habit['unit'];

    if (type == 'checkOff') {
      return _isCompleted(habit) ? 'Completed today' : 'Daily check-in';
    }

    if (type == 'daysSince') {
      return '$current days';
    }

    return '$current / $goal $unit';
  }

  Widget _buildWeekDots(Map<String, dynamic> habit) {
    final days = habit['weekly'] as List;

    return Row(
      children: List.generate(7, (index) {
        final active = days[index] == true;

        return Container(
          width: 17,
          height: 17,
          margin: const EdgeInsets.only(right: 5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active
                ? habit['color'] as Color
                : _background,
            border: Border.all(
              color: active
                  ? habit['color'] as Color
                  : _border,
            ),
          ),
          child: active
              ? const Icon(
                  Icons.check_rounded,
                  size: 11,
                  color: Colors.white,
                )
              : null,
        );
      }),
    );
  }

  Widget _buildHabitActions(
    Map<String, dynamic> habit,
    String type,
  ) {
    if (type == 'counter' || type == 'numeric') {
      return Row(
        children: [
          _actionButton(
            Icons.remove_rounded,
            () => _changeCounter(habit, -1),
          ),
          const SizedBox(width: 6),
          _actionButton(
            Icons.add_rounded,
            () => _changeCounter(habit, 1),
            filled: true,
            color: habit['color'] as Color,
          ),
        ],
      );
    }

    if (type == 'timer') {
      return Row(
        children: [
          _actionButton(
            Icons.refresh_rounded,
            () => _resetHabit(habit),
          ),
          const SizedBox(width: 6),
          _actionButton(
            Icons.play_arrow_rounded,
            () => _openHabit(habit),
            filled: true,
            color: habit['color'] as Color,
          ),
        ],
      );
    }

    return _buildSmallAction(habit);
  }

  Widget _buildSmallAction(Map<String, dynamic> habit) {
    final done = _isCompleted(habit);

    return InkWell(
      onTap: () => _toggleHabit(habit),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 33,
        height: 33,
        decoration: BoxDecoration(
          color: done
              ? const Color(0xFF4DAB86)
              : _background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: done
                ? const Color(0xFF4DAB86)
                : _border,
          ),
        ),
        child: Icon(
          done ? Icons.check_rounded : Icons.circle_outlined,
          size: 18,
          color: done ? Colors.white : _muted,
        ),
      ),
    );
  }

  Widget _actionButton(
    IconData icon,
    VoidCallback onTap, {
    bool filled = false,
    Color? color,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 31,
        height: 31,
        decoration: BoxDecoration(
          color: filled
              ? (color ?? Theme.of(context).colorScheme.primary)
              : _background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: filled
                ? (color ?? Theme.of(context).colorScheme.primary)
                : _border,
          ),
        ),
        child: Icon(
          icon,
          size: 17,
          color: filled ? Colors.white : _muted,
        ),
      ),
    );
  }

  Widget _buildCompletedHeader() {
    return InkWell(
      onTap: () {
        setState(() => _showCompleted = !_showCompleted);
      },
      child: Row(
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            size: 18,
            color: const Color(0xFF55A987),
          ),
          const SizedBox(width: 8),
          Text(
            'Completed',
            style: TextStyle(
              color: _text,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '${_completedHabits.length}',
            style: TextStyle(color: _muted, fontSize: 12),
          ),
          const Spacer(),
          Icon(
            _showCompleted
                ? Icons.keyboard_arrow_up_rounded
                : Icons.keyboard_arrow_down_rounded,
            color: _muted,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.spa_outlined,
            color: _muted,
            size: 34,
          ),
          const SizedBox(height: 10),
          Text(
            'No habits found',
            style: TextStyle(
              color: _text,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Try changing your filters or add a new habit.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return NavigationBar(
      height: 67,
      selectedIndex: _bottomIndex,
      backgroundColor: _surface,
      indicatorColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
      onDestinationSelected: (index) {
        setState(() => _bottomIndex = index);
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.checklist_rounded),
          label: 'Todos',
        ),
        NavigationDestination(
          icon: Icon(Icons.explore_outlined),
          selectedIcon: Icon(Icons.explore_rounded),
          label: 'Explore',
        ),
        NavigationDestination(
          icon: Icon(Icons.insert_chart_outlined_rounded),
          selectedIcon: Icon(Icons.insert_chart_rounded),
          label: 'Analytics',
        ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    final titles = ['Home', 'Todos', 'Explore', 'Analytics'];

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.construction_rounded,
            size: 40,
            color: _muted,
          ),
          const SizedBox(height: 10),
          Text(
            titles[_bottomIndex],
            style: TextStyle(
              color: _text,
              fontWeight: FontWeight.w800,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Coming soon',
            style: TextStyle(color: _muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}


  // Widget _buildTopBar() {
  //   return Container(
  //     height: 66,
  //     padding: const EdgeInsets.symmetric(horizontal: 17),
  //     decoration: BoxDecoration(
  //       color: surfaceColor,
  //       border: Border(
  //         bottom: BorderSide(color: borderColor),
  //       ),
  //     ),
  //     child: Row(
  //       children: [
  //         Container(
  //           width: 39,
  //           height: 39,
  //           decoration: BoxDecoration(
  //             color: AppColors.primaryDark,
  //             borderRadius: BorderRadius.circular(12),
  //           ),
  //           alignment: Alignment.center,
  //           child: const Text(
  //             'ST',
  //             style: TextStyle(
  //               color: Colors.white,
  //               fontSize: 16,
  //               fontWeight: FontWeight.w800,
  //               letterSpacing: 0.5,
  //             ),
  //           ),
  //         ),
  //         const Spacer(),

  //         // Streak
  //         Container(
  //           padding: const EdgeInsets.symmetric(
  //             horizontal: 10,
  //             vertical: 7,
  //           ),
  //           decoration: BoxDecoration(
  //             color: isDark
  //                 ? const Color(0xFF40352D)
  //                 : const Color(0xFFFFF3E5),
  //             borderRadius: BorderRadius.circular(30),
  //           ),
  //           child: const Row(
  //             children: [
  //               Icon(
  //                 Icons.local_fire_department_rounded,
  //                 color: AppColors.streak,
  //                 size: 19,
  //               ),
  //               SizedBox(width: 4),
  //               Text(
  //                 '12',
  //                 style: TextStyle(
  //                   color: Color(0xFFE5A653),
  //                   fontWeight: FontWeight.w800,
  //                   fontSize: 13,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),

  //         const SizedBox(width: 5),

  //         _topAction(
  //           icon: layout == HabitLayout.grid
  //               ? Icons.grid_view_rounded
  //               : Icons.view_agenda_rounded,
  //           onTap: () {
  //             setState(() {
  //               layout = layout == HabitLayout.grid
  //                   ? HabitLayout.list
  //                   : HabitLayout.grid;
  //             });
  //           },
  //         ),

  //         _topAction(
  //           icon: Icons.add_rounded,
  //           background: AppColors.primary,
  //           foreground: Colors.white,
  //           onTap:() async {
  //             final newHabit = await Navigator.push<Map<String, dynamic>>(
  //               context,
  //               MaterialPageRoute(
  //                 builder: (context) => const HabitDetailScreen(),
  //               ),
  //             );

  //             if (newHabit != null) {
  //               // Habit-ka cusub waxaa lagu soo celinayaa Home Screen.
  //               // Halkaan ayaan ku xiri doonaa habit list-kaaga.
  //             }
  //           },
  //         ),

  //         PopupMenuButton<String>(
  //           tooltip: 'More',
  //           icon: Icon(Icons.more_vert, color: textColor, size: 23),
  //           onSelected: (value) {
  //             if (value == 'theme') {
  //               widget.onToggleTheme();
  //             } else {
  //               showNotice('$value will be available soon.');
  //             }
  //           },
  //           itemBuilder: (context) => [
  //             const PopupMenuItem(
  //               value: 'Journal',
  //               child: Row(
  //                 children: [
  //                   Icon(Icons.menu_book_outlined),
  //                   SizedBox(width: 10),
  //                   Text('Journal'),
  //                 ],
  //               ),
  //             ),
  //             const PopupMenuItem(
  //               value: 'Settings',
  //               child: Row(
  //                 children: [
  //                   Icon(Icons.settings_outlined),
  //                   SizedBox(width: 10),
  //                   Text('Settings'),
  //                 ],
  //               ),
  //             ),
  //             PopupMenuItem(
  //               value: 'theme',
  //               child: Row(
  //                 children: [
  //                   Icon(isDark
  //                       ? Icons.light_mode_outlined
  //                       : Icons.dark_mode_outlined),
  //                   const SizedBox(width: 10),
  //                   Text(isDark ? 'Light Mode' : 'Dark Mode'),
  //                 ],
  //               ),
  //             ),
  //           ],
  //         ),

  //         // UPGRADE - NOT PROFILE
  //         _topAction(
  //           icon: Icons.workspace_premium_rounded,
  //           foreground: AppColors.primary,
  //           onTap: () => showNotice('Strickly Premium coming soon.'),
  //         ),
  //       ],
  //     ),
  //   );
  // }
