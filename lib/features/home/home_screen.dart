
import 'package:flutter/material.dart';
import 'package:strickly/features/home/create_habit_screen.dart';
import '../../app/theme/app_colors.dart';

enum HabitLayout { grid, list }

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
  int selectedTab = 0;
  HabitLayout layout = HabitLayout.grid;

  final List<Map<String, dynamic>> habits = [
    {
      'name': 'Drink Water',
      'description': '8 glasses every day',
      'icon': Icons.water_drop_outlined,
      'streak': 7,
      'completed': true,
      'color': Color(0xFFE5EFF3),
    },
    {
      'name': 'Read Books',
      'description': 'Read for 30 minutes',
      'icon': Icons.menu_book_outlined,
      'streak': 12,
      'completed': false,
      'color': Color(0xFFF0EAF4),
    },
    {
      'name': 'Morning Exercise',
      'description': 'Move your body',
      'icon': Icons.fitness_center_outlined,
      'streak': 5,
      'completed': false,
      'color': Color(0xFFF7EAF0),
    },
    {
      'name': 'Meditation',
      'description': '10 minutes of calm',
      'icon': Icons.self_improvement_outlined,
      'streak': 3,
      'completed': true,
      'color': Color(0xFFECEDE7),
    },
  ];

  int get completedCount =>
      habits.where((habit) => habit['completed'] == true).length;

  bool get isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get textColor =>
      isDark ? AppColors.darkText : AppColors.lightText;

  Color get secondaryColor =>
      isDark ? AppColors.darkSecondary : AppColors.lightSecondary;

  Color get surfaceColor =>
      isDark ? AppColors.darkSurface : AppColors.lightSurface;

  Color get borderColor =>
      isDark ? AppColors.darkBorder : AppColors.lightBorder;

  void showNotice(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primaryDark,
      ),
    );
  }


  void toggleHabit(int index) {
    setState(() {
      habits[index]['completed'] =
          !(habits[index]['completed'] as bool);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: IndexedStack(
                index: selectedTab,
                children: [
                  _buildHome(),
                  _buildPlaceholder(
                    Icons.checklist_rounded,
                    'Todos',
                    'Your tasks, lists and daily priorities.',
                  ),
                  _buildPlaceholder(
                    Icons.groups_rounded,
                    'Nest',
                    'Create groups, join challenges and grow together.',
                  ),
                  _buildPlaceholder(
                    Icons.insights_rounded,
                    'Analytics',
                    'See your consistency and personal growth.',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  // TOP NAVIGATION
  Widget _buildTopBar() {
    return Container(
      height: 66,
      padding: const EdgeInsets.symmetric(horizontal: 17),
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border(
          bottom: BorderSide(color: borderColor),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: AppColors.primaryDark,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Text(
              'ST',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const Spacer(),

          // Streak
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF40352D)
                  : const Color(0xFFFFF3E5),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.local_fire_department_rounded,
                  color: AppColors.streak,
                  size: 19,
                ),
                SizedBox(width: 4),
                Text(
                  '12',
                  style: TextStyle(
                    color: Color(0xFFE5A653),
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 5),

          _topAction(
            icon: layout == HabitLayout.grid
                ? Icons.grid_view_rounded
                : Icons.view_agenda_rounded,
            onTap: () {
              setState(() {
                layout = layout == HabitLayout.grid
                    ? HabitLayout.list
                    : HabitLayout.grid;
              });
            },
          ),

          _topAction(
            icon: Icons.add_rounded,
            background: AppColors.primary,
            foreground: Colors.white,
            onTap:() async {
              final newHabit = await Navigator.push<Map<String, dynamic>>(
                context,
                MaterialPageRoute(
                  builder: (context) => const CreateHabitScreen(),
                ),
              );

              if (newHabit != null) {
                // Habit-ka cusub waxaa lagu soo celinayaa Home Screen.
                // Halkaan ayaan ku xiri doonaa habit list-kaaga.
              }
            },
          ),

          PopupMenuButton<String>(
            tooltip: 'More',
            icon: Icon(Icons.more_vert, color: textColor, size: 23),
            onSelected: (value) {
              if (value == 'theme') {
                widget.onToggleTheme();
              } else {
                showNotice('$value will be available soon.');
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'Journal',
                child: Row(
                  children: [
                    Icon(Icons.menu_book_outlined),
                    SizedBox(width: 10),
                    Text('Journal'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'Settings',
                child: Row(
                  children: [
                    Icon(Icons.settings_outlined),
                    SizedBox(width: 10),
                    Text('Settings'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'theme',
                child: Row(
                  children: [
                    Icon(isDark
                        ? Icons.light_mode_outlined
                        : Icons.dark_mode_outlined),
                    const SizedBox(width: 10),
                    Text(isDark ? 'Light Mode' : 'Dark Mode'),
                  ],
                ),
              ),
            ],
          ),

          // UPGRADE - NOT PROFILE
          _topAction(
            icon: Icons.workspace_premium_rounded,
            foreground: AppColors.primary,
            onTap: () => showNotice('Strickly Premium coming soon.'),
          ),
        ],
      ),
    );
  }

  Widget _topAction({
    required IconData icon,
    required VoidCallback onTap,
    Color? background,
    Color? foreground,
  }) {
    return IconButton(
      onPressed: onTap,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(
        minWidth: 36,
        minHeight: 42,
      ),
      padding: const EdgeInsets.all(7),
      style: IconButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground ?? textColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      icon: Icon(icon, size: 21),
    );
  }

  // HOME CONTENT
  Widget _buildHome() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 23, 18, 25),
      children: [
        Text(
          'Good morning',
          style: TextStyle(
            color: textColor,
            fontSize: 25,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Make today count. One step at a time.',
          style: TextStyle(
            color: secondaryColor,
            fontSize: 13,
          ),
        ),

        const SizedBox(height: 22),
        _buildProgressCard(),

        const SizedBox(height: 25),
        _buildFilters(),

        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(
                'My Habits',
                style: TextStyle(
                  color: textColor,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${habits.length} habits',
              style: TextStyle(
                color: secondaryColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),

        if (habits.isEmpty)
          _buildEmptyState()
        else if (layout == HabitLayout.grid)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: habits.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.08,
            ),
            itemBuilder: (context, index) =>
                _buildGridHabit(habits[index], index),
          )
        else
          ...List.generate(
            habits.length,
            (index) => _buildListHabit(habits[index], index),
          ),
      ],
    );
  }

  // DARK FEATURE CARD INSIDE LIGHT HOME
  Widget _buildProgressCard() {
    final progress = habits.isEmpty
        ? 0.0
        : completedCount / habits.length;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF493B50)
            : AppColors.primaryDark,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.15),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "TODAY'S OVERVIEW",
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Your daily progress',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 49,
                height: 49,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.18),
              valueColor: const AlwaysStoppedAnimation(
                AppColors.accent,
              ),
            ),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: AppColors.accent,
                size: 16,
              ),
              const SizedBox(width: 7),
              Text(
                '$completedCount of ${habits.length} habits completed',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => showNotice('Habit filters coming soon.'),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.filter_list_rounded,
              color: AppColors.primary,
              size: 20,
            ),
            const SizedBox(width: 9),
            Text(
              'Filters',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const Spacer(),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: secondaryColor,
            ),
          ],
        ),
      ),
    );
  }

  // GRID HABIT
  Widget _buildGridHabit(
    Map<String, dynamic> habit,
    int index,
  ) {
    final completed = habit['completed'] as bool;
    final tileColor = habit['color'] as Color;

    return InkWell(
      borderRadius: BorderRadius.circular(19),
      onTap: () => toggleHabit(index),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 39,
                  height: 39,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF403747)
                        : tileColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    habit['icon'] as IconData,
                    color: isDark
                        ? AppColors.accent
                        : AppColors.primary,
                    size: 20,
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: AppColors.streak,
                  size: 16,
                ),
                const SizedBox(width: 3),
                Text(
                  '${habit['streak']}',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              habit['name'] as String,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              habit['description'] as String,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: secondaryColor,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  completed
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  color: completed
                      ? AppColors.success
                      : secondaryColor,
                  size: 17,
                ),
                const SizedBox(width: 5),
                Text(
                  completed ? 'Done today' : 'Mark complete',
                  style: TextStyle(
                    color: completed
                        ? AppColors.success
                        : secondaryColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // LIST HABIT
  Widget _buildListHabit(
    Map<String, dynamic> habit,
    int index,
  ) {
    final completed = habit['completed'] as bool;

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF403747)
                  : AppColors.lavender,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              habit['icon'] as IconData,
              color: isDark ? AppColors.accent : AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit['name'] as String,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  habit['description'] as String,
                  style: TextStyle(
                    color: secondaryColor,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department_rounded,
                      color: AppColors.streak,
                      size: 14,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${habit['streak']} day streak',
                      style: TextStyle(
                        color: secondaryColor,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => toggleHabit(index),
            icon: Icon(
              completed
                  ? Icons.check_circle_rounded
                  : Icons.circle_outlined,
              color: completed
                  ? AppColors.success
                  : secondaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Icon(
            Icons.track_changes_rounded,
            size: 40,
            color: AppColors.primary,
          ),
          const SizedBox(height: 10),
          Text(
            'Start with one small habit',
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Build a routine that moves you forward.',
            style: TextStyle(color: secondaryColor, fontSize: 12),
          ),
          const SizedBox(height: 13),
          FilledButton.icon(
            onPressed: () async {
              final newHabit = await Navigator.push<Map<String, dynamic>>(
                context,
                MaterialPageRoute(
                  builder: (context) => const CreateHabitScreen(),
                ),
              );

              if (newHabit != null) {
                // Habit-ka cusub waxaa lagu soo celinayaa Home Screen.
                // Halkaan ayaan ku xiri doonaa habit list-kaaga.
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('Add your first habit'),
          ),
        ],
      ),
    );
  }

  // BOTTOM NAVIGATION
  Widget _buildBottomBar() {
    return NavigationBar(
      selectedIndex: selectedTab,
      onDestinationSelected: (index) {
        setState(() => selectedTab = index);
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.checklist_outlined),
          selectedIcon: Icon(Icons.checklist_rounded),
          label: 'Todos',
        ),
        NavigationDestination(
          icon: Icon(Icons.groups_outlined),
          selectedIcon: Icon(Icons.groups_rounded),
          label: 'Nest',
        ),
        NavigationDestination(
          icon: Icon(Icons.insights_outlined),
          selectedIcon: Icon(Icons.insights_rounded),
          label: 'Analytics',
        ),
      ],
    );
  }

  Widget _buildPlaceholder(
    IconData icon,
    String title,
    String description,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF403747)
                    : AppColors.lavender,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                icon,
                color: isDark ? AppColors.accent : AppColors.primary,
                size: 34,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: TextStyle(
                color: textColor,
                fontSize: 23,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: secondaryColor,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
