
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

// ============================================================
// MODELS & ENUMS
// ============================================================

enum GoalPeriod { yearly, quarterly, monthly, weekly, daily }

enum GoalStatus { notStarted, inProgress, completed, paused, cancelled }

enum GoalsView { dashboard, planner, list, tree, timeline, reviews }

extension GoalPeriodX on GoalPeriod {
  String get label => switch (this) {
        GoalPeriod.yearly => 'Yearly',
        GoalPeriod.quarterly => 'Quarterly',
        GoalPeriod.monthly => 'Monthly',
        GoalPeriod.weekly => 'Weekly',
        GoalPeriod.daily => 'Daily',
      };
}

extension GoalStatusX on GoalStatus {
  String get label => switch (this) {
        GoalStatus.notStarted => 'Not started',
        GoalStatus.inProgress => 'In progress',
        GoalStatus.completed => 'Completed',
        GoalStatus.paused => 'Paused',
        GoalStatus.cancelled => 'Cancelled',
      };

  Color get color => switch (this) {
        GoalStatus.notStarted => const Color(0xFF9293A8),
        GoalStatus.inProgress => const Color(0xFF72749A),
        GoalStatus.completed => const Color(0xFF72B69A),
        GoalStatus.paused => const Color(0xFFE9B76F),
        GoalStatus.cancelled => const Color(0xFFE27F91),
      };
}

class _GoalMilestone {
  final String id;
  String title;
  bool completed;
  DateTime? dueDate;

  _GoalMilestone({
    required this.id,
    required this.title,
    this.completed = false,
    this.dueDate,
  });
}

class _GoalReflection {
  final String id;
  final DateTime date;
  final String wentWell;
  final String challenges;
  final String lessons;
  final String nextSteps;

  _GoalReflection({
    required this.id,
    required this.date,
    required this.wentWell,
    required this.challenges,
    required this.lessons,
    required this.nextSteps,
  });
}

class _Goal {
  final String id;
  String title;
  String description;
  GoalPeriod period;
  GoalStatus status;
  String? parentId;
  DateTime startDate;
  DateTime? deadline;
  DateTime? completedAt;
  double current;
  double? target;
  String unit;
  String icon;
  Color color;
  int priority;
  List<_GoalMilestone> milestones;
  List<_GoalReflection> reflections;

  _Goal({
    required this.id,
    required this.title,
    required this.period,
    this.description = '',
    this.status = GoalStatus.notStarted,
    this.parentId,
    required this.startDate,
    this.deadline,
    this.completedAt,
    this.current = 0,
    this.target,
    this.unit = '',
    this.icon = '🎯',
    this.color = const Color(0xFF72749A),
    this.priority = 2,
    List<_GoalMilestone>? milestones,
    List<_GoalReflection>? reflections,
  })  : milestones = milestones ?? [],
        reflections = reflections ?? [];

  double get progress {
    if (status == GoalStatus.completed) return 1;
    if (target == null || target! <= 0) return 0;
    return (current / target!).clamp(0.0, 1.0);
  }

  bool get overdue {
    if (deadline == null || status == GoalStatus.completed) return false;
    return DateUtils.dateOnly(deadline!)
        .isBefore(DateUtils.dateOnly(DateTime.now()));
  }
}

// ============================================================
// GOALS SCREEN
// ============================================================

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  static const primary = Color(0xFF72749A);
  static const darkPrimary = Color(0xFF555775);
  static const accent = Color(0xFFF58EAE);
  static const background = Color(0xFFF7F7FA);
  static const success = Color(0xFF72B69A);
  static const warning = Color(0xFFE9B76F);
  static const danger = Color(0xFFE27F91);

  final Uuid _uuid = const Uuid();
  final TextEditingController _searchController = TextEditingController();
  final List<_Goal> _goals = [];

  GoalsView _view = GoalsView.dashboard;
  GoalPeriod? _periodFilter;
  GoalStatus? _statusFilter;
  String _search = '';
  bool _showCompleted = true;

  int get _total => _goals.length;

  int get _completed =>
      _goals.where((g) => g.status == GoalStatus.completed).length;

  int get _active => _goals
      .where((g) =>
          g.status == GoalStatus.inProgress ||
          g.status == GoalStatus.notStarted)
      .length;

  int get _overdue => _goals.where((g) => g.overdue).length;

  double get _overallProgress {
    if (_goals.isEmpty) return 0;
    return _goals.fold<double>(0, (sum, g) => sum + g.progress) /
        _goals.length;
  }

  List<_Goal> get _filtered {
    return _goals.where((goal) {
      if (_periodFilter != null && goal.period != _periodFilter) {
        return false;
      }
      if (_statusFilter != null && goal.status != _statusFilter) {
        return false;
      }
      if (!_showCompleted && goal.status == GoalStatus.completed) {
        return false;
      }

      final query = _search.trim().toLowerCase();
      if (query.isNotEmpty &&
          !goal.title.toLowerCase().contains(query) &&
          !goal.description.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _header(),
                  const SizedBox(height: 22),
                  _overview(),
                  const SizedBox(height: 24),
                  _viewSelector(),
                  const SizedBox(height: 18),
                  _searchField(),
                  const SizedBox(height: 12),
                  _filters(),
                  const SizedBox(height: 22),
                  _content(),
                ]),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openGoalForm(),
        backgroundColor: primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New goal'),
      ),
    );
  }

  // ============================================================
  // HEADER & OVERVIEW
  // ============================================================

  Widget _header() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Goals',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  color: darkPrimary,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Plan with purpose. Progress with clarity.',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Goal reviews',
          onPressed: () => setState(() => _view = GoalsView.reviews),
          icon: const Icon(Icons.rate_review_outlined, color: primary),
        ),
        IconButton(
          tooltip: 'Reset filters',
          onPressed: _resetFilters,
          icon: const Icon(Icons.filter_alt_off_outlined, color: darkPrimary),
        ),
      ],
    );
  }

  void _resetFilters() {
    setState(() {
      _periodFilter = null;
      _statusFilter = null;
      _search = '';
      _searchController.clear();
      _showCompleted = true;
    });
  }

  Widget _overview() {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primary, darkPrimary],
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
              const Expanded(
                child: Text(
                  'Overall progress',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ),
              Text(
                '${(_overallProgress * 100).round()}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _overallProgress,
              minHeight: 8,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation(accent),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _stat('Total', '$_total'),
              _stat('Active', '$_active'),
              _stat('Completed', '$_completed'),
              _stat('Overdue', '$_overdue'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String title, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(title,
              style: const TextStyle(color: Colors.white70, fontSize: 10)),
        ],
      ),
    );
  }

  // ============================================================
  // NAVIGATION & FILTERS
  // ============================================================

  Widget _viewSelector() {
    const items = [
      (GoalsView.dashboard, 'Overview', Icons.dashboard_outlined),
      (GoalsView.planner, 'Planner', Icons.calendar_month_outlined),
      (GoalsView.list, 'List', Icons.view_list_rounded),
      (GoalsView.tree, 'Tree', Icons.account_tree_outlined),
      (GoalsView.timeline, 'Timeline', Icons.timeline_rounded),
      (GoalsView.reviews, 'Reviews', Icons.rate_review_outlined),
    ];

    return SizedBox(
      height: 43,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 7),
        itemBuilder: (context, index) {
          final item = items[index];
          final selected = _view == item.$1;

          return ChoiceChip(
            selected: selected,
            onSelected: (_) => setState(() => _view = item.$1),
            avatar: Icon(
              item.$3,
              size: 16,
              color: selected ? Colors.white : primary,
            ),
            label: Text(item.$2),
            selectedColor: primary,
            backgroundColor: Colors.white,
            side: BorderSide(
              color: selected ? primary : Colors.grey.shade200,
            ),
            labelStyle: TextStyle(
              color: selected ? Colors.white : darkPrimary,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          );
        },
      ),
    );
  }

  Widget _searchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _search = value),
      decoration: InputDecoration(
        hintText: 'Search goals...',
        prefixIcon: const Icon(Icons.search_rounded, color: primary),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _filters() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _filterButton(
          _periodFilter?.label ?? 'All periods',
          _choosePeriod,
        ),
        _filterButton(
          _statusFilter?.label ?? 'All statuses',
          _chooseStatus,
        ),
        FilterChip(
          label: const Text('Hide completed'),
          selected: !_showCompleted,
          onSelected: (value) => setState(() => _showCompleted = !value),
          selectedColor: const Color(0xFFECECF5),
        ),
      ],
    );
  }

  Widget _filterButton(String title, VoidCallback action) {
    return ActionChip(
      onPressed: action,
      label: Text(title),
      avatar: const Icon(Icons.keyboard_arrow_down, size: 17),
      backgroundColor: Colors.white,
      side: BorderSide(color: Colors.grey.shade200),
    );
  }

  Future<void> _choosePeriod() async {
    final result = await showModalBottomSheet<GoalPeriod?>(
      context: context,
      builder: (sheetContext) => _choiceSheet<GoalPeriod>(
        sheetContext,
        'Select period',
        GoalPeriod.values,
        (item) => item.label,
      ),
    );

    if (!mounted) return;
    setState(() => _periodFilter = result);
  }

  Future<void> _chooseStatus() async {
    final result = await showModalBottomSheet<GoalStatus?>(
      context: context,
      builder: (sheetContext) => _choiceSheet<GoalStatus>(
        sheetContext,
        'Select status',
        GoalStatus.values,
        (item) => item.label,
      ),
    );

    if (!mounted) return;
    setState(() => _statusFilter = result);
  }

  Widget _choiceSheet<T>(
    BuildContext sheetContext,
    String title,
    List<T> values,
    String Function(T) label,
  ) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 17,
                color: darkPrimary,
              ),
            ),
            ListTile(
              title: const Text('All'),
              onTap: () => Navigator.pop(sheetContext, null),
            ),
            ...values.map(
              (item) => ListTile(
                title: Text(label(item)),
                onTap: () => Navigator.pop(sheetContext, item),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // MAIN CONTENT
  // ============================================================

  Widget _content() {
    final goals = _filtered;

    if (_view == GoalsView.reviews) return _reviewsView();
    if (goals.isEmpty) return _emptyState();

    return switch (_view) {
      GoalsView.dashboard => _dashboard(goals),
      GoalsView.planner => _planner(goals),
      GoalsView.list => _list(goals),
      GoalsView.tree => _tree(),
      GoalsView.timeline => _timeline(goals),
      GoalsView.reviews => _reviewsView(),
    };
  }

  Widget _dashboard(List<_Goal> goals) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Your goals by period'),
        const SizedBox(height: 12),
        ...GoalPeriod.values.map((period) {
          final items = goals.where((g) => g.period == period).toList();
          if (items.isEmpty) return const SizedBox.shrink();
          return _periodSection(period, items);
        }),
      ],
    );
  }

  Widget _periodSection(GoalPeriod period, List<_Goal> items) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 19),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                period.label,
                style: const TextStyle(
                  color: darkPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              const SizedBox(width: 8),
              _smallCount('${items.length}'),
            ],
          ),
          const SizedBox(height: 10),
          ...items.map(_goalCard),
        ],
      ),
    );
  }

  Widget _planner(List<_Goal> goals) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Planning workspace'),
        const SizedBox(height: 6),
        Text(
          'See how your goals are distributed across different time horizons.',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
        const SizedBox(height: 16),
        ...GoalPeriod.values.map((period) {
          final items = goals.where((g) => g.period == period).toList();
          final progress = items.isEmpty
              ? 0.0
              : items.fold<double>(0, (sum, g) => sum + g.progress) /
                  items.length;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: _surface(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        period.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: darkPrimary,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    Text('${items.length} goals'),
                  ],
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 7,
                  color: primary,
                  backgroundColor: const Color(0xFFECECF2),
                  borderRadius: BorderRadius.circular(10),
                ),
                const SizedBox(height: 7),
                Text(
                  '${(progress * 100).round()}% average progress',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                ...items.take(3).map(_compactGoal),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _list(List<_Goal> goals) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('${goals.length} goals'),
        const SizedBox(height: 12),
        ...goals.map(_goalCard),
      ],
    );
  }

  List<_Goal> _children(String id) =>
      _goals.where((g) => g.parentId == id).toList();

  List<_Goal> _roots() {
    final ids = _goals.map((g) => g.id).toSet();
    return _goals
        .where((g) => g.parentId == null || !ids.contains(g.parentId))
        .toList();
  }

  Widget _tree() {
    final roots = _roots();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Goal hierarchy'),
        const SizedBox(height: 6),
        Text(
          'Explore how your larger goals connect to smaller actions.',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
        const SizedBox(height: 15),
        if (roots.isEmpty)
          _emptyState(
            title: 'No goals to display',
            message: 'Create a goal to start your hierarchy.',
          )
        else
          ...roots.map((goal) => _treeNode(goal, {}, 0)),
      ],
    );
  }

  Widget _treeNode(_Goal goal, Set<String> visited, int depth) {
    if (visited.contains(goal.id)) return const SizedBox.shrink();

    final nextVisited = {...visited, goal.id};

    return Padding(
      padding: EdgeInsets.only(left: depth * 15.0),
      child: Column(
        children: [
          _goalCard(goal),
          ..._children(goal.id).map(
            (child) => _treeNode(child, nextVisited, depth + 1),
          ),
        ],
      ),
    );
  }

  Widget _timeline(List<_Goal> goals) {
    final sorted = [...goals]
      ..sort((a, b) =>
          (a.deadline ?? a.startDate).compareTo(b.deadline ?? b.startDate));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Timeline'),
        const SizedBox(height: 14),
        ...sorted.map((goal) {
          final date = goal.deadline ?? goal.startDate;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 58,
                child: Column(
                  children: [
                    Text(
                      _month(date.month),
                      style: const TextStyle(
                        color: primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      '${date.day}',
                      style: const TextStyle(
                        color: darkPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Container(
                      height: 80,
                      width: 1,
                      color: const Color(0xFFDCDCE8),
                    ),
                  ],
                ),
              ),
              Expanded(child: _goalCard(goal)),
            ],
          );
        }),
      ],
    );
  }

  // ============================================================
  // GOAL CARD
  // ============================================================

  Widget _goalCard(_Goal goal) {
    return InkWell(
      onTap: () => _goalDetails(goal),
      borderRadius: BorderRadius.circular(17),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(15),
        decoration: _surface(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: goal.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(goal.icon, style: const TextStyle(fontSize: 20)),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: darkPrimary,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${goal.period.label} • ${goal.status.label}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') _openGoalForm(existing: goal);
                    if (value == 'complete') _complete(goal);
                    if (value == 'reopen') _reopen(goal);
                    if (value == 'delete') _delete(goal);
                    if (value == 'review') _addReflection(goal);
                    if (value == 'child') _createGoalForParent(goal);
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit goal'),
                    ),
                    const PopupMenuItem(
                      value: 'child',
                      child: Text('Create sub-goal'),
                    ),
                    if (goal.status != GoalStatus.completed)
                      const PopupMenuItem(
                        value: 'complete',
                        child: Text('Mark completed'),
                      ),
                    if (goal.status == GoalStatus.completed)
                      const PopupMenuItem(
                        value: 'reopen',
                        child: Text('Reopen'),
                      ),
                    const PopupMenuItem(
                      value: 'review',
                      child: Text('Add reflection'),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete'),
                    ),
                  ],
                ),
              ],
            ),
            if (goal.description.isNotEmpty) ...[
              const SizedBox(height: 11),
              Text(
                goal.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: goal.progress,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(10),
                    backgroundColor: const Color(0xFFEDEDF2),
                    color: goal.color,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${(goal.progress * 100).round()}%',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: darkPrimary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Row(
              children: [
                Icon(
                  goal.overdue
                      ? Icons.warning_amber_rounded
                      : Icons.flag_outlined,
                  size: 13,
                  color: goal.overdue ? danger : Colors.grey,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    goal.deadline == null
                        ? 'No deadline'
                        : goal.overdue
                            ? 'Overdue • ${_date(goal.deadline!)}'
                            : 'Due ${_date(goal.deadline!)}',
                    style: TextStyle(
                      fontSize: 10,
                      color: goal.overdue ? danger : Colors.grey,
                    ),
                  ),
                ),
                if (goal.milestones.isNotEmpty)
                  Text(
                    '${goal.milestones.where((m) => m.completed).length}/${goal.milestones.length} milestones',
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _compactGoal(_Goal goal) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(
        goal.title,
        style: const TextStyle(fontSize: 12, color: darkPrimary),
      ),
      trailing: Text(
        '${(goal.progress * 100).round()}%',
        style: const TextStyle(color: primary, fontSize: 11),
      ),
      onTap: () => _goalDetails(goal),
    );
  }

  // ============================================================
  // CREATE & EDIT GOAL - ONE METHOD ONLY
  // ============================================================

  Future<void> _openGoalForm({
    _Goal? existing,
    String? parentId,
  }) async {
    final titleController =
        TextEditingController(text: existing?.title ?? '');
    final descriptionController =
        TextEditingController(text: existing?.description ?? '');
    final targetController = TextEditingController(
      text: existing?.target?.toString() ?? '',
    );
    final unitController =
        TextEditingController(text: existing?.unit ?? '');

    GoalPeriod period = existing?.period ??
        (parentId == null
            ? GoalPeriod.monthly
            : GoalPeriod.values[
                (_findGoal(parentId)?.period.index ?? 1) + 1]);
    GoalStatus status = existing?.status ?? GoalStatus.notStarted;
    String? selectedParent = existing?.parentId ?? parentId;
    String icon = existing?.icon ?? '🎯';
    Color color = existing?.color ?? primary;
    int priority = existing?.priority ?? 2;
    DateTime start = existing?.startDate ?? DateTime.now();
    DateTime? deadline = existing?.deadline;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final candidates = _goals.where((g) {
              if (existing != null && g.id == existing.id) return false;
              if (g.period.index >= period.index) return false;
              if (g.status == GoalStatus.cancelled) return false;
              if (existing != null &&
                  _descendants(existing.id).contains(g.id)) {
                return false;
              }
              return true;
            }).toList();

            if (selectedParent != null &&
                !candidates.any((g) => g.id == selectedParent)) {
              selectedParent = null;
            }

            return AlertDialog(
              backgroundColor: Colors.white,
              title: Text(existing == null ? 'Create goal' : 'Edit goal'),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: titleController,
                        autofocus: true,
                        decoration: const InputDecoration(
                          labelText: 'Goal title',
                          hintText: 'What do you want to achieve?',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: descriptionController,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<GoalPeriod>(
                        value: period,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Period'),
                        items: GoalPeriod.values
                            .where((p) {
                              if (parentId == null && selectedParent == null) {
                                return true;
                              }
                              final parent = _findGoal(selectedParent ?? '');
                              return parent == null ||
                                  p.index > parent.period.index;
                            })
                            .map((p) => DropdownMenuItem(
                                  value: p,
                                  child: Text(p.label),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => period = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String?>(
                        value: selectedParent,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Parent goal',
                          helperText:
                              'Optional. Choose a larger goal or keep it standalone.',
                        ),
                        items: [
                          const DropdownMenuItem<String?>(
                            value: null,
                            child: Text('Standalone goal'),
                          ),
                          ...candidates.map(
                            (g) => DropdownMenuItem<String?>(
                              value: g.id,
                              child: Text('${g.title} • ${g.period.label}'),
                            ),
                          ),
                        ],
                        onChanged: (value) =>
                            setDialogState(() => selectedParent = value),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: targetController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Measurable target (optional)',
                          hintText: 'e.g. 20',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: unitController,
                        decoration: const InputDecoration(
                          labelText: 'Unit',
                          hintText: 'Books, hours, lessons...',
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<GoalStatus>(
                        value: status,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: GoalStatus.values
                            .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s.label),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => status = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Start date'),
                        subtitle: Text(_date(start)),
                        trailing:
                            const Icon(Icons.calendar_today_outlined),
                        onTap: () async {
                          final date = await showDatePicker(
                            context: dialogContext,
                            initialDate: start,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (date != null) {
                            setDialogState(() => start = date);
                          }
                        },
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Deadline'),
                        subtitle: Text(
                          deadline == null
                              ? 'No deadline'
                              : _date(deadline!),
                        ),
                        trailing: const Icon(Icons.event_outlined),
                        onTap: () async {
                          final date = await showDatePicker(
                            context: dialogContext,
                            initialDate: deadline ?? start,
                            firstDate: start,
                            lastDate: DateTime(2100),
                          );
                          if (date != null) {
                            setDialogState(() => deadline = date);
                          }
                        },
                      ),
                      if (deadline != null)
                        TextButton(
                          onPressed: () =>
                              setDialogState(() => deadline = null),
                          child: const Text('Remove deadline'),
                        ),
                      const SizedBox(height: 8),
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Appearance',
                          style: TextStyle(
                            color: darkPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 9),
                      Wrap(
                        spacing: 12,
                        children: [
                          for (final item in [
                            ('🎯', primary),
                            ('📚', const Color(0xFF8B79B9)),
                            ('💼', const Color(0xFF6C91A6)),
                            ('💪', success),
                            ('🌱', const Color(0xFF91A879)),
                            ('✨', accent),
                            ('❤️', danger),
                          ])
                            GestureDetector(
                              onTap: () => setDialogState(() {
                                icon = item.$1;
                                color = item.$2;
                              }),
                              child: Container(
                                width: 39,
                                height: 39,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: item.$2.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: color == item.$2
                                        ? item.$2
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                                child: Text(item.$1,
                                    style: const TextStyle(fontSize: 19)),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        value: priority,
                        decoration:
                            const InputDecoration(labelText: 'Priority'),
                        items: const [
                          DropdownMenuItem(value: 1, child: Text('High')),
                          DropdownMenuItem(value: 2, child: Text('Medium')),
                          DropdownMenuItem(value: 3, child: Text('Low')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => priority = value);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: primary),
                  onPressed: () {
                    final name = titleController.text.trim();
                    final targetText = targetController.text.trim();
                    final targetValue =
                        targetText.isEmpty ? null : double.tryParse(targetText);

                    if (name.isEmpty) {
                      _message('Please enter a goal title.');
                      return;
                    }
                    if (targetText.isNotEmpty &&
                        (targetValue == null || targetValue <= 0)) {
                      _message('Please enter a valid target.');
                      return;
                    }
                    if (deadline != null && deadline!.isBefore(start)) {
                      _message('Deadline cannot be before start date.');
                      return;
                    }

                    if (selectedParent != null) {
                      final parent = _findGoal(selectedParent!);
                      if (parent == null ||
                          parent.period.index >= period.index) {
                        _message('Select a valid parent goal.');
                        return;
                      }
                    }

                    // Do not allow changing a parent period in a way
                    // that makes its existing children invalid.
                    if (existing != null) {
                      final invalidChild = _children(existing.id).any(
                        (child) => child.period.index <= period.index,
                      );
                      if (invalidChild) {
                        _message(
                          'This period conflicts with an existing sub-goal.',
                        );
                        return;
                      }
                    }

                    if (existing == null) {
                      final newGoal = _Goal(
                        id: _uuid.v4(),
                        title: name,
                        description: descriptionController.text.trim(),
                        period: period,
                        status: status,
                        parentId: selectedParent,
                        startDate: start,
                        deadline: deadline,
                        target: targetValue,
                        unit: unitController.text.trim(),
                        icon: icon,
                        color: color,
                        priority: priority,
                      );

                      if (status == GoalStatus.completed) {
                        newGoal.completedAt = DateTime.now();
                      }
                      _goals.add(newGoal);
                    } else {
                      existing
                        ..title = name
                        ..description = descriptionController.text.trim()
                        ..period = period
                        ..status = status
                        ..parentId = selectedParent
                        ..startDate = start
                        ..deadline = deadline
                        ..target = targetValue
                        ..unit = unitController.text.trim()
                        ..icon = icon
                        ..color = color
                        ..priority = priority;

                      if (status == GoalStatus.completed) {
                        existing.completedAt ??= DateTime.now();
                      } else {
                        existing.completedAt = null;
                      }
                    }

                    setState(() {});
                    Navigator.pop(dialogContext, true);
                  },
                  child: Text(existing == null ? 'Create goal' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    descriptionController.dispose();
    targetController.dispose();
    unitController.dispose();

    if (result == true && mounted) {
      _message(existing == null ? 'Goal created.' : 'Goal updated.');
    }
  }

  // ============================================================
  // GOAL RELATIONSHIPS
  // ============================================================

  _Goal? _findGoal(String id) {
    for (final goal in _goals) {
      if (goal.id == id) return goal;
    }
    return null;
  }

  Set<String> _descendants(String id) {
    final result = <String>{};
    final queue = <String>[id];

    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      for (final child in _children(current)) {
        if (result.add(child.id)) queue.add(child.id);
      }
    }
    return result;
  }

  Future<void> _createGoalForParent(_Goal parent) async {
    if (parent.period == GoalPeriod.daily) {
      _message('Daily goals cannot have smaller-period child goals.');
      return;
    }
    await _openGoalForm(parentId: parent.id);
  }

  // ============================================================
  // GOAL DETAILS
  // ============================================================

  Future<void> _goalDetails(_Goal goal) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _detailsSheet(goal),
    );

    if (mounted) setState(() {});
  }

  Widget _detailsSheet(_Goal goal) {
    final progressController = TextEditingController(
      text: goal.current.toString(),
    );
    final milestoneController = TextEditingController();

    return StatefulBuilder(
      builder: (context, updateSheet) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.87,
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          child: Column(
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: ListView(
                  children: [
                    Row(
                      children: [
                        Text(goal.icon,
                            style: const TextStyle(fontSize: 28)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            goal.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: darkPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _openGoalForm(existing: goal);
                          },
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${goal.period.label} • ${goal.status.label}',
                      style: const TextStyle(color: primary),
                    ),
                    if (goal.description.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(goal.description),
                    ],
                    const SizedBox(height: 22),
                    _sectionTitle('Progress'),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: goal.progress,
                      minHeight: 8,
                      color: goal.color,
                      backgroundColor: const Color(0xFFEDEDF2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    const SizedBox(height: 8),
                    Text('${(goal.progress * 100).round()}% completed'),
                    if (goal.target != null) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: progressController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText: 'Current progress (${goal.unit})',
                        ),
                        onSubmitted: (value) {
                          _updateProgress(goal, value);
                          updateSheet(() {});
                        },
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          _incrementButton('+1', 1, goal, updateSheet),
                          _incrementButton('+5', 5, goal, updateSheet),
                          _incrementButton('+10', 10, goal, updateSheet),
                        ],
                      ),
                    ],
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(child: _sectionTitle('Milestones')),
                        Text(
                          '${goal.milestones.where((m) => m.completed).length}/${goal.milestones.length}',
                          style: const TextStyle(color: primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...goal.milestones.map(
                      (milestone) => CheckboxListTile(
                        value: milestone.completed,
                        activeColor: primary,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          milestone.title,
                          style: TextStyle(
                            decoration: milestone.completed
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        subtitle: milestone.dueDate == null
                            ? null
                            : Text('Due ${_date(milestone.dueDate!)}'),
                        secondary: IconButton(
                          icon: const Icon(Icons.delete_outline, color: danger),
                          onPressed: () {
                            setState(
                              () => goal.milestones.remove(milestone),
                            );
                            updateSheet(() {});
                          },
                        ),
                        onChanged: (value) {
                          setState(
                            () => milestone.completed = value ?? false,
                          );
                          updateSheet(() {});
                        },
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: milestoneController,
                            decoration: const InputDecoration(
                              hintText: 'New milestone',
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            final value = milestoneController.text.trim();
                            if (value.isEmpty) return;
                            setState(() {
                              goal.milestones.add(
                                _GoalMilestone(
                                  id: _uuid.v4(),
                                  title: value,
                                ),
                              );
                            });
                            milestoneController.clear();
                            updateSheet(() {});
                          },
                          icon: const Icon(Icons.add_circle, color: primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    _sectionTitle('Sub-goals'),
                    const SizedBox(height: 8),
                    ..._children(goal.id).map(
                      (child) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.subdirectory_arrow_right,
                          color: primary,
                        ),
                        title: Text(child.title),
                        subtitle: Text(child.period.label),
                        trailing: Text('${(child.progress * 100).round()}%'),
                        onTap: () {
                          Navigator.pop(context);
                          _goalDetails(child);
                        },
                      ),
                    ),
                    if (_children(goal.id).isEmpty)
                      const Text(
                        'No sub-goals yet.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _createGoalForParent(goal);
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Break down into sub-goals'),
                    ),
                    const SizedBox(height: 20),
                    _sectionTitle('Goal reflection'),
                    const SizedBox(height: 8),
                    ...goal.reflections.reversed.map(
                      (reflection) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: _surface(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _date(reflection.date),
                              style: const TextStyle(
                                color: primary,
                                fontSize: 10,
                              ),
                            ),
                            _reflectionText(
                                'What went well', reflection.wentWell),
                            _reflectionText(
                                'Challenges', reflection.challenges),
                            _reflectionText(
                                'Lessons learned', reflection.lessons),
                            _reflectionText(
                                'Next steps', reflection.nextSteps),
                          ],
                        ),
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _addReflection(goal);
                      },
                      icon: const Icon(Icons.edit_note_rounded),
                      label: const Text('Write reflection'),
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor:
                            goal.status == GoalStatus.completed
                                ? warning
                                : success,
                      ),
                      onPressed: () {
                        if (goal.status == GoalStatus.completed) {
                          _reopen(goal);
                        } else {
                          _complete(goal);
                        }
                        Navigator.pop(context);
                      },
                      child: Text(
                        goal.status == GoalStatus.completed
                            ? 'Reopen goal'
                            : 'Mark as completed',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _updateProgress(_Goal goal, String value) {
    final parsed = double.tryParse(value);
    if (parsed == null || parsed < 0) {
      _message('Enter a valid progress value.');
      return;
    }

    setState(() {
      goal.current = parsed;
      if (goal.target != null && parsed >= goal.target!) {
        goal.status = GoalStatus.completed;
        goal.completedAt = DateTime.now();
      } else if (parsed > 0) {
        goal.status = GoalStatus.inProgress;
        goal.completedAt = null;
      } else {
        goal.status = GoalStatus.notStarted;
        goal.completedAt = null;
      }
    });
  }

  Widget _incrementButton(
    String label,
    double amount,
    _Goal goal,
    StateSetter updateSheet,
  ) {
    return OutlinedButton(
      onPressed: () {
        if (goal.status == GoalStatus.completed) return;
        setState(() {
          goal.current += amount;
          if (goal.target != null && goal.current >= goal.target!) {
            goal.status = GoalStatus.completed;
            goal.completedAt = DateTime.now();
          } else {
            goal.status = GoalStatus.inProgress;
          }
        });
        updateSheet(() {});
      },
      child: Text(label),
    );
  }

  // ============================================================
  // REFLECTIONS
  // ============================================================

  Widget _reviewsView() {
    final reflections = _goals
        .expand((goal) => goal.reflections.map((r) => (goal, r)))
        .toList()
      ..sort((a, b) => b.$2.date.compareTo(a.$2.date));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Goal reviews'),
        const SizedBox(height: 7),
        Text(
          'Reflect on your progress, understand challenges and plan your next steps.',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
        const SizedBox(height: 16),
        if (reflections.isEmpty)
          _emptyState(
            title: 'No reflections yet',
            message: 'Open a goal and add your first reflection.',
          )
        else
          ...reflections.map((entry) {
            final goal = entry.$1;
            final reflection = entry.$2;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: _surface(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    goal.title,
                    style: const TextStyle(
                      color: darkPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _date(reflection.date),
                    style: const TextStyle(color: Colors.grey, fontSize: 10),
                  ),
                  const SizedBox(height: 12),
                  _reflectionText('What went well', reflection.wentWell),
                  _reflectionText('Challenges', reflection.challenges),
                  _reflectionText('Lessons learned', reflection.lessons),
                  _reflectionText('Next steps', reflection.nextSteps),
                ],
              ),
            );
          }),
      ],
    );
  }

  Future<void> _addReflection(_Goal goal) async {
    final wentWell = TextEditingController();
    final challenges = TextEditingController();
    final lessons = TextEditingController();
    final nextSteps = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Goal reflection'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              children: [
                _reflectionInput(wentWell, 'What went well?'),
                _reflectionInput(challenges, 'What challenges did you face?'),
                _reflectionInput(lessons, 'What did you learn?'),
                _reflectionInput(nextSteps, 'What are your next steps?'),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (wentWell.text.trim().isEmpty &&
                  challenges.text.trim().isEmpty &&
                  lessons.text.trim().isEmpty &&
                  nextSteps.text.trim().isEmpty) {
                _message('Write something before saving.');
                return;
              }

              goal.reflections.add(
                _GoalReflection(
                  id: _uuid.v4(),
                  date: DateTime.now(),
                  wentWell: wentWell.text.trim(),
                  challenges: challenges.text.trim(),
                  lessons: lessons.text.trim(),
                  nextSteps: nextSteps.text.trim(),
                ),
              );

              Navigator.pop(dialogContext, true);
            },
            child: const Text('Save reflection'),
          ),
        ],
      ),
    );

    wentWell.dispose();
    challenges.dispose();
    lessons.dispose();
    nextSteps.dispose();

    if (saved == true && mounted) {
      setState(() {});
      _message('Reflection saved.');
    }
  }

  Widget _reflectionInput(
    TextEditingController controller,
    String label,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        maxLines: 3,
        decoration: InputDecoration(
          labelText: label,
          alignLabelWithHint: true,
        ),
      ),
    );
  }

  Widget _reflectionText(String title, String value) {
    if (value.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: primary,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 3),
          Text(value, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  // ============================================================
  // COMPLETE, REOPEN & DELETE
  // ============================================================

  void _complete(_Goal goal) {
    setState(() {
      goal.status = GoalStatus.completed;
      goal.completedAt = DateTime.now();
    });
  }

  void _reopen(_Goal goal) {
    setState(() {
      goal.status = goal.current > 0
          ? GoalStatus.inProgress
          : GoalStatus.notStarted;
      goal.completedAt = null;
    });
  }

  Future<void> _delete(_Goal goal) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete goal?'),
        content: Text(
          'Delete "${goal.title}"? Its child goals will be moved to its parent.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: danger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() {
      for (final child in _children(goal.id)) {
        child.parentId = goal.parentId;
      }
      _goals.removeWhere((g) => g.id == goal.id);
    });

    _message('Goal deleted.');
  }

  // ============================================================
  // COMMON WIDGETS & HELPERS
  // ============================================================

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: darkPrimary,
        fontSize: 17,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _smallCount(String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFECECF5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        value,
        style: const TextStyle(
          color: primary,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _emptyState({
    String title = 'No goals found',
    String message = 'Create a goal or change your filters.',
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: _surface(),
      child: Column(
        children: [
          const Icon(Icons.track_changes_rounded, size: 42, color: primary),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              color: darkPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => _openGoalForm(),
            icon: const Icon(Icons.add),
            label: const Text('Create goal'),
          ),
        ],
      ),
    );
  }

  BoxDecoration _surface() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: const Color(0xFFEDEDF2)),
    );
  }

  String _month(int month) {
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    return months[month - 1];
  }

  String _date(DateTime date) => '${date.day}/${date.month}/${date.year}';

  void _message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(value)),
    );
  }
}
