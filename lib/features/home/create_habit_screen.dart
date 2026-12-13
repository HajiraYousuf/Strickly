
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

enum HabitType { checkOff, counter, timer, daysSince, numeric }

class CreateHabitScreen extends StatefulWidget {
  const CreateHabitScreen({super.key});

  @override
  State<CreateHabitScreen> createState() => _CreateHabitScreenState();
}

class _CreateHabitScreenState extends State<CreateHabitScreen> {
  final nameController = TextEditingController();
  final descriptionController = TextEditingController();
  final goalController = TextEditingController(text: '8');
  final unitController = TextEditingController(text: 'glasses');
  final incrementController = TextEditingController(text: '1');
  final valueController = TextEditingController();
  final daysController = TextEditingController();
  final goalTargetController = TextEditingController();
  final goalUnitController = TextEditingController();

  HabitType selectedType = HabitType.checkOff;
  String selectedCategory = 'General';
  final categories = ['General'];

  String selectedFrequency = 'Daily';
  final Set<int> selectedDays = {0, 1, 2, 3, 4, 5, 6};
  final Set<int> selectedMonthDates = {1};

  String timerMode = 'Pomodoro';
  int workMinutes = 25;
  int breakMinutes = 5;
  int pomodoroCycles = 4;

  bool advancedOpen = false;
  DateTime startDate = DateTime.now();
  DateTime? endDate;
  bool useEndDate = false;

  bool goalEnabled = false;
  String priority = 'Medium';

  bool reminderEnabled = false;
  bool smartReminders = true;
  bool skipCompletedReminder = true;
  final List<Map<String, dynamic>> reminders = [];

  final List<Map<String, dynamic>> subtasks = [];

  DateTime lastResetDate = DateTime.now();

  final weekdays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday',
    'Friday', 'Saturday', 'Sunday'
  ];

  final shortDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  final habitColors = [
    const Color(0xFF72749A),
    const Color(0xFFF58EAE),
    const Color(0xFF80A99A),
    const Color(0xFFE9B76F),
    const Color(0xFF8CA8C7),
    const Color(0xFFB08EBE),
    const Color(0xFFE27F91),
    const Color(0xFF5C9C9A),
  ];

  final habitIcons = [
    Icons.water_drop_rounded,
    Icons.menu_book_rounded,
    Icons.fitness_center_rounded,
    Icons.self_improvement_rounded,
    Icons.directions_walk_rounded,
    Icons.favorite_rounded,
    Icons.bedtime_rounded,
    Icons.edit_note_rounded,
    Icons.restaurant_rounded,
    Icons.code_rounded,
    Icons.spa_rounded,
    Icons.check_circle_rounded,
  ];

  final emojiOptions = [
    '💧', '📚', '🏃', '🧘', '❤️',
    '🌱', '💻', '✍️', '🥗', '😴'
  ];

  Color selectedColor = AppColors.primary;
  IconData selectedIcon = Icons.water_drop_rounded;
  String? selectedEmoji;

  final Map<String, Color> priorityColors = {
    'Low': const Color(0xFF72B69A),
    'Medium': const Color(0xFFE9B76F),
    'High': const Color(0xFFE58A65),
    'Urgent': const Color(0xFFE27F91),
  };

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    goalController.dispose();
    unitController.dispose();
    incrementController.dispose();
    valueController.dispose();
    daysController.dispose();
    goalTargetController.dispose();
    goalUnitController.dispose();

    for (final item in subtasks) {
      (item['name'] as TextEditingController).dispose();
      (item['description'] as TextEditingController).dispose();
    }
    super.dispose();
  }

  bool get isDark => Theme.of(context).brightness == Brightness.dark;

  Color get textColor =>
      isDark ? AppColors.darkText : AppColors.lightText;

  Color get secondaryColor =>
      isDark ? AppColors.darkSecondary : AppColors.lightSecondary;

  Color get surfaceColor =>
      isDark ? AppColors.darkCard : Colors.white;

  Color get borderColor =>
      isDark ? AppColors.darkBorder : AppColors.lightBorder;

  Color get fieldColor =>
      isDark ? AppColors.darkSurface : const Color(0xFFF7F7FA);

  String get typeName => switch (selectedType) {
    HabitType.checkOff => 'CHECK_OFF',
    HabitType.counter => 'COUNTER',
    HabitType.timer => 'TIMER',
    HabitType.daysSince => 'DAYS_SINCE',
    HabitType.numeric => 'NUMERIC',
  };

  String get habitName =>
      nameController.text.trim().isEmpty
          ? 'this habit'
          : nameController.text.trim();

  String get frequencyDescription {
    switch (selectedFrequency) {
      case 'Daily':
        return 'every day';
      case 'Weekly':
        final days = selectedDays.map((i) => shortDays[i]).join(', ');
        return 'every week on $days';
      case 'Monthly':
        final dates = selectedMonthDates.toList()..sort();
        return 'every month on ${dates.join(', ')}';
      default:
        final days = selectedDays.map((i) => shortDays[i]).join(', ');
        return 'on your selected days ($days)';
    }
  }

  String get goalDescription {
    final goal = goalController.text.trim();
    final unit = unitController.text.trim();

    if (selectedType == HabitType.checkOff) {
      return 'complete this habit once';
    }

    if (selectedType == HabitType.counter) {
      return 'complete $goal $unit';
    }

    if (selectedType == HabitType.timer) {
      if (timerMode == 'Pomodoro') {
        return 'focus for ${workMinutes * pomodoroCycles} minutes';
      }
      return 'spend $goal $unit';
    }

    if (selectedType == HabitType.numeric) {
      if (goal.isNotEmpty && unit.isNotEmpty) {
        return 'reach $goal $unit';
      }
      return 'track your $habitName progress';
    }

    return 'track your $habitName progress';
  }

  String get commitmentText {
    String duration = '';

    if (useEndDate && endDate != null) {
      duration =
          ' until ${endDate!.day}/${endDate!.month}/${endDate!.year}';
    } else if (!useEndDate &&
        int.tryParse(daysController.text.trim()) != null &&
        int.parse(daysController.text.trim()) > 0) {
      duration = ' for ${daysController.text.trim()} days';
    }

    return 'I commit to $goalDescription $frequencyDescription$duration.';
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  BoxDecoration cardDecoration({Color? color}) {
    return BoxDecoration(
      color: color ?? surfaceColor,
      borderRadius: BorderRadius.circular(17),
      border: Border.all(color: borderColor),
    );
  }

  Widget sectionTitle(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: textColor,
            fontSize: 16,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(color: secondaryColor, fontSize: 11),
          ),
        ],
      ],
    );
  }

  Widget fieldLabel(String title) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        color: secondaryColor,
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: .7,
      ),
    );
  }

  InputDecoration inputDecoration(
    String hint,
    IconData icon,
  ) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: secondaryColor, fontSize: 12),
      prefixIcon: Icon(icon, size: 18, color: AppColors.primary),
      filled: true,
      fillColor: fieldColor,
      contentPadding: const EdgeInsets.all(13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
      ),
    );
  }

  Widget smallField(
    String label,
    TextEditingController controller,
    String hint, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fieldLabel(label),
        const SizedBox(height: 7),
        TextField(
          controller: controller,
          keyboardType: keyboard,
          style: TextStyle(color: textColor, fontSize: 13),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: secondaryColor, fontSize: 11),
            filled: true,
            fillColor: fieldColor,
            contentPadding: const EdgeInsets.all(12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary),
            ),
          ),
        ),
      ],
    );
  }

  Widget choiceChips(
    List<String> values,
    String selected,
    ValueChanged<String> onChanged,
  ) {
    return Wrap(
      spacing: 7,
      runSpacing: 8,
      children: values.map((value) {
        final active = selected == value;
        return ChoiceChip(
          label: Text(value),
          selected: active,
          showCheckmark: false,
          onSelected: (_) => onChanged(value),
          selectedColor: AppColors.primary,
          backgroundColor: fieldColor,
          side: BorderSide(
            color: active ? AppColors.primary : borderColor,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          labelStyle: TextStyle(
            color: active ? Colors.white : textColor,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        );
      }).toList(),
    );
  }

  Widget advancedCard(String title, IconData icon, Widget child) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(15),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: .11),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(19, 12, 19, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildIntro(),
                    const SizedBox(height: 25),
                    sectionTitle('Habit details'),
                    const SizedBox(height: 11),
                    buildDetails(),
                    const SizedBox(height: 23),
                    sectionTitle('Category'),
                    const SizedBox(height: 11),
                    buildCategories(),
                    const SizedBox(height: 23),
                    sectionTitle(
                      'Choose habit type',
                      subtitle: 'Select how you want to track your progress.',
                    ),
                    const SizedBox(height: 12),
                    buildHabitTypes(),
                    const SizedBox(height: 13),
                    buildTypeConfiguration(),
                    const SizedBox(height: 24),
                    sectionTitle(
                      'Schedule',
                      subtitle: 'Choose when you want to do this habit.',
                    ),
                    const SizedBox(height: 11),
                    buildSchedule(),
                    const SizedBox(height: 19),
                    buildAdvancedSettings(),
                    const SizedBox(height: 13),
                    buildCommitment(),
                    const SizedBox(height: 24),
                    buildSaveButton(),
                    const SizedBox(height: 13),
                    Center(
                      child: Text(
                        'Small steps create big changes.',
                        style: TextStyle(
                          color: secondaryColor,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(15, 7, 15, 7),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back_rounded, color: textColor),
          ),
          const SizedBox(width: 5),
          Text(
            'Create Habit',
            style: TextStyle(
              color: textColor,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: secondaryColor),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildIntro() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(21),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF77799F), Color(0xFF555775)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Build a better you.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  'Create a habit. Stay consistent. See your progress.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .85),
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.auto_awesome_rounded,
            color: Color(0xFFF58EAE),
            size: 41,
          ),
        ],
      ),
    );
  }

  Widget buildDetails() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          fieldLabel('HABIT NAME'),
          const SizedBox(height: 8),
          TextField(
            controller: nameController,
            onChanged: (_) => setState(() {}),
            style: TextStyle(color: textColor, fontSize: 14),
            decoration: inputDecoration(
              'e.g. Drink more water',
              Icons.edit_rounded,
            ),
          ),
          const SizedBox(height: 15),
          fieldLabel('DESCRIPTION · OPTIONAL'),
          const SizedBox(height: 8),
          TextField(
            controller: descriptionController,
            maxLines: 2,
            style: TextStyle(color: textColor, fontSize: 13),
            decoration: inputDecoration(
              'Write a little about this habit...',
              Icons.notes_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCategories() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ...categories.map((category) {
          final active = selectedCategory == category;
          return ChoiceChip(
            label: Text(category),
            selected: active,
            showCheckmark: false,
            onSelected: (_) => setState(() => selectedCategory = category),
            selectedColor: AppColors.primary,
            backgroundColor: surfaceColor,
            side: BorderSide(
              color: active ? AppColors.primary : borderColor,
            ),
            labelStyle: TextStyle(
              color: active ? Colors.white : textColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          );
        }),
        ActionChip(
          avatar: const Icon(
            Icons.add,
            size: 16,
            color: AppColors.primary,
          ),
          label: const Text('New category'),
          onPressed: addCategory,
        ),
      ],
    );
  }

  Future<void> addCategory() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Create category'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Category name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(ctx, controller.text.trim());
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (result != null && mounted) {
      setState(() {
        if (!categories.contains(result)) categories.add(result);
        selectedCategory = result;
      });
    }
  }

  Widget buildHabitTypes() {
    final options = [
      (HabitType.checkOff, 'Check-off', Icons.check_circle_outline, const Color(0xFF72749A)),
      (HabitType.counter, 'Counter', Icons.add_circle_outline, const Color(0xFF80A99A)),
      (HabitType.timer, 'Timer / Focus', Icons.timer_outlined, const Color(0xFFE9B76F)),
      (HabitType.daysSince, 'Days Since', Icons.calendar_month, const Color(0xFFF58EAE)),
      (HabitType.numeric, 'Measurement', Icons.show_chart, const Color(0xFF8CA8C7)),
    ];

    return Wrap(
      spacing: 7,
      runSpacing: 8,
      children: options.map((item) {
        final active = selectedType == item.$1;
        return InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () => setState(() => selectedType = item.$1),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: active ? AppColors.primary : surfaceColor,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: active ? AppColors.primary : borderColor,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  item.$3,
                  size: 15,
                  color: active ? Colors.white : item.$4,
                ),
                const SizedBox(width: 6),
                Text(
                  item.$2,
                  style: TextStyle(
                    color: active ? Colors.white : textColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (active) ...[
                  const SizedBox(width: 4),
                  const Icon(Icons.check, color: Colors.white, size: 13),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget buildTypeConfiguration() {
    return Container(
      key: ValueKey(selectedType),
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: isDark ? .15 : .07),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: .23),
        ),
      ),
      child: switch (selectedType) {
        HabitType.checkOff => buildCheckOffConfig(),
        HabitType.counter => buildCounterConfig(),
        HabitType.timer => buildTimerConfig(),
        HabitType.daysSince => buildDaysSinceConfig(),
        HabitType.numeric => buildNumericConfig(),
      },
    );
  }

  Widget buildCheckOffConfig() {
    return Row(
      children: [
        const Icon(
          Icons.check_circle_outline,
          color: AppColors.primary,
          size: 22,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Complete this habit once when you finish it.',
            style: TextStyle(color: textColor, fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget buildCounterConfig() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fieldLabel('COUNTER GOAL'),
        const SizedBox(height: 11),
        Row(
          children: [
            Expanded(
              child: smallField(
                'Target',
                goalController,
                '8',
                keyboard: TextInputType.number,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: smallField('Unit', unitController, 'glasses'),
            ),
          ],
        ),
        const SizedBox(height: 11),
        smallField(
          'Increment per tap',
          incrementController,
          '1',
          keyboard: TextInputType.number,
        ),
        const SizedBox(height: 10),
        exampleBox('Example: 0 / 8 glasses · +1 each tap'),
      ],
    );
  }

  Widget buildTimerConfig() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fieldLabel('TIMER MODE'),
        const SizedBox(height: 9),
        choiceChips(
          ['Pomodoro', 'Stopwatch', 'Countdown'],
          timerMode,
          (v) => setState(() => timerMode = v),
        ),
        const SizedBox(height: 14),
        if (timerMode == 'Pomodoro') ...[
          Row(
            children: [
              Expanded(
                child: numberStepper(
                  'Work minutes',
                  workMinutes,
                  (v) => setState(() => workMinutes = v),
                  1,
                  180,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: numberStepper(
                  'Break minutes',
                  breakMinutes,
                  (v) => setState(() => breakMinutes = v),
                  1,
                  60,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          numberStepper(
            'Pomodoro cycles',
            pomodoroCycles,
            (v) => setState(() => pomodoroCycles = v),
            1,
            12,
          ),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: smallField(
                  'Goal duration',
                  goalController,
                  '30',
                  keyboard: TextInputType.number,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: smallField('Unit', unitController, 'minutes'),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget buildDaysSinceConfig() {
    final today = DateTime.now();
    final reset = DateTime(
      lastResetDate.year,
      lastResetDate.month,
      lastResetDate.day,
    );
    final days = today.difference(reset).inDays;

    return Column(
      children: [
        Text(
          '$days',
          style: const TextStyle(
            color: AppColors.primary,
            fontSize: 38,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          'DAYS SINCE',
          style: TextStyle(
            color: secondaryColor,
            letterSpacing: 2,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => setState(() => lastResetDate = DateTime.now()),
          icon: const Icon(Icons.restart_alt),
          label: const Text('Reset today'),
        ),
      ],
    );
  }

  Widget buildNumericConfig() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: smallField('Unit', unitController, 'kg')),
            const SizedBox(width: 10),
            Expanded(
              child: smallField(
                'Target',
                goalController,
                '60',
                keyboard: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 11),
        smallField(
          'Initial value',
          valueController,
          'Enter today’s value',
          keyboard: const TextInputType.numberWithOptions(decimal: true),
        ),
      ],
    );
  }

  Widget numberStepper(
    String label,
    int value,
    ValueChanged<int> onChanged,
    int min,
    int max,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fieldLabel(label),
        const SizedBox(height: 7),
        Container(
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: value > min ? () => onChanged(value - 1) : null,
                icon: const Icon(Icons.remove, size: 16),
              ),
              Expanded(
                child: Text(
                  '$value',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                onPressed: value < max ? () => onChanged(value + 1) : null,
                icon: const Icon(Icons.add, size: 16),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget exampleBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Text(
        text,
        style: TextStyle(color: textColor, fontSize: 10),
      ),
    );
  }

  Widget buildSchedule() {
    final options = [
      ('Daily', 'Every day', Icons.today_rounded),
      ('Weekly', 'Choose weekdays', Icons.view_week_rounded),
      ('Monthly', 'Choose dates', Icons.calendar_month_rounded),
      ('Custom', 'Your own schedule', Icons.tune_rounded),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          fieldLabel('REPEAT'),
          const SizedBox(height: 11),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: options.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              mainAxisExtent: 67,
            ),
            itemBuilder: (context, index) {
              final item = options[index];
              final active = selectedFrequency == item.$1;
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => setState(() {
                  selectedFrequency = item.$1;
                  if (item.$1 == 'Daily') {
                    selectedDays
                      ..clear()
                      ..addAll([0, 1, 2, 3, 4, 5, 6]);
                  }
                  if (item.$1 == 'Weekly' && selectedDays.isEmpty) {
                    selectedDays.add(0);
                  }
                  if (item.$1 == 'Monthly' && selectedMonthDates.isEmpty) {
                    selectedMonthDates.add(1);
                  }
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: active
                        ? AppColors.primary.withValues(alpha: .11)
                        : fieldColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: active ? AppColors.primary : borderColor,
                      width: active ? 1.4 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        item.$3,
                        color: active ? AppColors.primary : secondaryColor,
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.$1,
                              style: TextStyle(
                                color: textColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.$2,
                              style: TextStyle(
                                color: secondaryColor,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (active)
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.primary,
                          size: 17,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (selectedFrequency == 'Weekly' ||
              selectedFrequency == 'Custom') ...[
            const SizedBox(height: 17),
            fieldLabel('REPEAT ON'),
            const SizedBox(height: 9),
            Wrap(
              spacing: 7,
              runSpacing: 8,
              children: List.generate(7, (i) {
                final active = selectedDays.contains(i);
                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => setState(() {
                    if (active) {
                      selectedDays.remove(i);
                    } else {
                      selectedDays.add(i);
                    }
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 43,
                    height: 43,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : fieldColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: active ? AppColors.primary : borderColor,
                      ),
                    ),
                    child: Text(
                      shortDays[i],
                      style: TextStyle(
                        color: active ? Colors.white : textColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
          if (selectedFrequency == 'Monthly') ...[
            const SizedBox(height: 17),
            fieldLabel('SELECT DATES OF THE MONTH'),
            const SizedBox(height: 9),
            Wrap(
              spacing: 6,
              runSpacing: 7,
              children: List.generate(31, (i) {
                final day = i + 1;
                final active = selectedMonthDates.contains(day);
                return InkWell(
                  borderRadius: BorderRadius.circular(9),
                  onTap: () => setState(() {
                    if (active) {
                      selectedMonthDates.remove(day);
                    } else {
                      selectedMonthDates.add(day);
                    }
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : fieldColor,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(
                        color: active ? AppColors.primary : borderColor,
                      ),
                    ),
                    child: Text(
                      '$day',
                      style: TextStyle(
                        color: active ? Colors.white : textColor,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
          if (selectedFrequency == 'Custom') ...[
            const SizedBox(height: 10),
            Text(
              'Choose the exact weekdays on which this habit should repeat.',
              style: TextStyle(color: secondaryColor, fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }

  Widget buildAdvancedSettings() {
    return Column(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () => setState(() => advancedOpen = !advancedOpen),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: cardDecoration(),
            child: Row(
              children: [
                Container(
                  width: 37,
                  height: 37,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: .11),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    color: AppColors.primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Advanced settings',
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Timeline, appearance, subtasks and more',
                        style: TextStyle(
                          color: secondaryColor,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  advancedOpen
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: secondaryColor,
                ),
              ],
            ),
          ),
        ),
        if (advancedOpen) ...[
          const SizedBox(height: 12),
          advancedCard(
            'Timeline',
            Icons.calendar_month_rounded,
            buildTimeline(),
          ),
          advancedCard(
            'Appearance',
            Icons.palette_outlined,
            buildAppearance(),
          ),
          advancedCard(
            'Subtasks',
            Icons.checklist_rounded,
            buildSubtasks(),
          ),
          advancedCard(
            'Priority',
            Icons.flag_rounded,
            buildPriority(),
          ),
          advancedCard(
            'Reminders',
            Icons.notifications_none_rounded,
            buildReminders(),
          ),
        ],
      ],
    );
  }

  Widget buildTimeline() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        dateTile('Start date', startDate, () => chooseDate(true)),
        const SizedBox(height: 16),
        fieldLabel('GOAL COMPLETION'),
        const SizedBox(height: 9),
        choiceChips(
          ['After days', 'End date'],
          useEndDate ? 'End date' : 'After days',
          (v) => setState(() {
            useEndDate = v == 'End date';
            if (!useEndDate) {
              endDate = null;
            }
          }),
        ),
        const SizedBox(height: 11),
        if (!useEndDate)
          smallField(
            'Duration in days',
            daysController,
            'e.g. 30',
            keyboard: TextInputType.number,
          )
        else
          dateTile(
            'End date',
            endDate ?? startDate,
            () => chooseDate(false),
          ),
        if (endDate != null) ...[
          const SizedBox(height: 9),
          Text(
            'Target date: ${endDate!.day}/${endDate!.month}/${endDate!.year}',
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }

  Widget dateTile(String label, DateTime date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: fieldColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              size: 17,
              color: AppColors.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: secondaryColor,
                  fontSize: 11,
                ),
              ),
            ),
            Text(
              '${date.day}/${date.month}/${date.year}',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 7),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: secondaryColor,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> chooseDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? startDate : (endDate ?? startDate),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;

    setState(() {
      if (isStart) {
        startDate = picked;
        if (endDate != null && endDate!.isBefore(startDate)) {
          endDate = null;
        }
      } else {
        endDate = picked;
        useEndDate = true;
        daysController.clear();
      }
    });
  }

  Widget buildAppearance() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fieldLabel('LIVE PREVIEW'),
        const SizedBox(height: 9),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: selectedColor.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: selectedColor,
                child: selectedEmoji == null
                    ? Icon(selectedIcon, color: Colors.white)
                    : Text(
                        selectedEmoji!,
                        style: const TextStyle(fontSize: 21),
                      ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  habitName == 'this habit' ? 'Your habit name' : habitName,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
              const Icon(
                Icons.check_circle_outline,
                color: AppColors.success,
              ),
            ],
          ),
        ),
        const SizedBox(height: 17),
        fieldLabel('CHOOSE EMOJI'),
        const SizedBox(height: 9),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: emojiOptions.map((emoji) {
            final active = selectedEmoji == emoji;
            return InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => setState(() => selectedEmoji = emoji),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: active
                      ? selectedColor.withValues(alpha: .15)
                      : fieldColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: active ? selectedColor : borderColor,
                  ),
                ),
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 19),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 17),
        fieldLabel('CHOOSE ICON'),
        const SizedBox(height: 9),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: habitIcons.map((icon) {
            final active = selectedIcon == icon && selectedEmoji == null;
            return InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => setState(() {
                selectedIcon = icon;
                selectedEmoji = null;
              }),
              child: Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(
                  color: active
                      ? selectedColor.withValues(alpha: .15)
                      : fieldColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: active ? selectedColor : borderColor,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: active ? selectedColor : secondaryColor,
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 17),
        fieldLabel('THEME COLOR'),
        const SizedBox(height: 10),
        Wrap(
          spacing: 11,
          children: habitColors.map((color) {
            final active = selectedColor == color;
            return GestureDetector(
              onTap: () => setState(() => selectedColor = color),
              child: Container(
                width: 31,
                height: 31,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: active
                      ? Border.all(color: textColor, width: 2)
                      : null,
                ),
                child: active
                    ? const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 16,
                      )
                    : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

    Widget buildSubtasks() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Break your habit into smaller, manageable steps.',
            style: TextStyle(color: secondaryColor, fontSize: 11),
          ),
          const SizedBox(height: 12),

          if (subtasks.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 22),
              decoration: BoxDecoration(
                color: fieldColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.playlist_add_rounded,
                    color: secondaryColor,
                    size: 26,
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'No subtasks added yet',
                    style: TextStyle(
                      color: secondaryColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Add small steps to make your habit easier.',
                    style: TextStyle(
                      color: secondaryColor.withValues(alpha: .7),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),

          ...subtasks.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            final controller = item['name'] as TextEditingController;
            final goal = item['goal'] as Map<String, dynamic>?;

            return Container(
              margin: const EdgeInsets.only(bottom: 9),
              padding: const EdgeInsets.fromLTRB(12, 11, 8, 11),
              decoration: BoxDecoration(
                color: fieldColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.check_circle_outline_rounded,
                      color: AppColors.primary,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 10),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          controller.text.isEmpty
                              ? 'Untitled subtask'
                              : controller.text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 5),

                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: .08),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '${item['frequency']}',
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            if (goal != null) ...[
                              const SizedBox(width: 6),
                              Text(
                                '${goal['target']} ${goal['unit']}',
                                style: TextStyle(
                                  color: secondaryColor,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                    visualDensity: VisualDensity.compact,
                    splashRadius: 20,
                    onPressed: () => setState(() {
                      (item['name'] as TextEditingController).dispose();
                      (item['description'] as TextEditingController).dispose();
                      subtasks.removeAt(i);
                    }),
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.danger,
                      size: 19,
                    ),
                  ),
                ],
              ),
            );
          }),

          const SizedBox(height: 7),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: addSubtask,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text(
                'Add subtask',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: BorderSide(
                  color: AppColors.primary.withValues(alpha: .45),
                ),
                backgroundColor: AppColors.primary.withValues(alpha: .03),
                minimumSize: const Size.fromHeight(42),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ),
        ],
      );
    }
    Future<void> addSubtask() async {
      final name = TextEditingController();
      final description = TextEditingController();
      final target = TextEditingController();
      final unit = TextEditingController();
      final reminderMessage = TextEditingController();

      String frequency = 'Daily';
      String customFrequency = 'Every 2 days';
      final Set<int> days = {0, 1, 2, 3, 4, 5, 6};
      final Set<int> monthDates = {1};
      bool goalOn = false;
      bool reminderOn = false;
      TimeOfDay reminderTime = const TimeOfDay(hour: 8, minute: 0);

      final result = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => StatefulBuilder(
          builder: (ctx, refresh) {
            final frequencies = [
              {'name': 'Daily', 'icon': Icons.today_rounded},
              {'name': 'Weekly', 'icon': Icons.view_week_rounded},
              {'name': 'Monthly', 'icon': Icons.calendar_month_rounded},
              {'name': 'Custom', 'icon': Icons.tune_rounded},
            ];

            Widget sectionTitle(String title, {String? subtitle}) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .5,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: secondaryColor,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ],
              );
            }

            Widget frequencySelector() {
              return Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: fieldColor,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: frequencies.map((item) {
                    final value = item['name'] as String;
                    final icon = item['icon'] as IconData;
                    final selected = frequency == value;

                    return Expanded(
                      child: GestureDetector(
                        onTap: () => refresh(() => frequency = value),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            vertical: 10,
                            horizontal: 2,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: selected
                                ? [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(
                                        alpha: .18,
                                      ),
                                      blurRadius: 7,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Column(
                            children: [
                              Icon(
                                icon,
                                size: 17,
                                color: selected
                                    ? Colors.white
                                    : secondaryColor,
                              ),
                              const SizedBox(height: 5),
                              Text(
                                value,
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: selected
                                      ? Colors.white
                                      : secondaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            }

            Widget weeklySelector() {
              const labels = [
                'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
              ];

              return Wrap(
                spacing: 6,
                runSpacing: 8,
                children: List.generate(7, (i) {
                  final selected = days.contains(i);

                  return GestureDetector(
                    onTap: () => refresh(() {
                      selected ? days.remove(i) : days.add(i);
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 39,
                      height: 39,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary
                            : fieldColor,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(
                          color: selected
                              ? AppColors.primary
                              : borderColor,
                        ),
                      ),
                      child: Text(
                        labels[i],
                        style: TextStyle(
                          color: selected ? Colors.white : secondaryColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );
                }),
              );
            }

            Widget monthlySelector() {
              return Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: fieldColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${monthDates.length} date${monthDates.length == 1 ? '' : 's'} selected',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Select dates',
                          style: TextStyle(
                            color: secondaryColor,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 31,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        crossAxisSpacing: 5,
                        mainAxisSpacing: 6,
                        childAspectRatio: 1,
                      ),
                      itemBuilder: (context, index) {
                        final day = index + 1;
                        final selected = monthDates.contains(day);

                        return GestureDetector(
                          onTap: () => refresh(() {
                            selected
                                ? monthDates.remove(day)
                                : monthDates.add(day);
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primary
                                  : surfaceColor,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: selected
                                    ? AppColors.primary
                                    : borderColor,
                              ),
                            ),
                            child: Text(
                              '$day',
                              style: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : textColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            }

            Widget customSelector() {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: fieldColor,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: borderColor),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: customFrequency,
                    isExpanded: true,
                    dropdownColor: surfaceColor,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppColors.primary,
                    ),
                    style: TextStyle(
                      color: textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    items: [
                      'Every 2 days',
                      'Every 3 days',
                      'Every 5 days',
                      'Every week',
                      'Every 2 weeks',
                    ].map((value) {
                      return DropdownMenuItem(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        refresh(() => customFrequency = value);
                      }
                    },
                  ),
                ),
              );
            }

            return AlertDialog(
              backgroundColor: surfaceColor,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 5),
              contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              actionsPadding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              title: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: .10),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.playlist_add_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'New subtask',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Create a smaller step for your habit',
                          style: TextStyle(
                            color: secondaryColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      sectionTitle('SUBTASK NAME'),
                      const SizedBox(height: 7),
                      TextField(
                        controller: name,
                        autofocus: true,
                        style: TextStyle(color: textColor, fontSize: 12),
                        decoration: inputDecoration(
                          'e.g. Read 10 pages',
                          Icons.edit_rounded,
                        ),
                      ),
                      const SizedBox(height: 15),

                      sectionTitle('DESCRIPTION', subtitle: 'Optional'),
                      const SizedBox(height: 7),
                      TextField(
                        controller: description,
                        maxLines: 2,
                        style: TextStyle(color: textColor, fontSize: 12),
                        decoration: inputDecoration(
                          'What does this step involve?',
                          Icons.notes_rounded,
                        ),
                      ),
                      const SizedBox(height: 19),

                      sectionTitle(
                        'FREQUENCY',
                        subtitle: 'Choose when this subtask should repeat.',
                      ),
                      const SizedBox(height: 9),
                      frequencySelector(),

                      if (frequency == 'Weekly') ...[
                        const SizedBox(height: 15),
                        sectionTitle(
                          'REPEAT ON',
                          subtitle: 'Select one or more days.',
                        ),
                        const SizedBox(height: 9),
                        weeklySelector(),
                      ],

                      if (frequency == 'Monthly') ...[
                        const SizedBox(height: 15),
                        sectionTitle(
                          'MONTHLY DATES',
                          subtitle: 'Choose the dates you want to repeat.',
                        ),
                        const SizedBox(height: 9),
                        monthlySelector(),
                      ],

                      if (frequency == 'Custom') ...[
                        const SizedBox(height: 15),
                        sectionTitle(
                          'CUSTOM INTERVAL',
                          subtitle: 'Set your own repeating schedule.',
                        ),
                        const SizedBox(height: 9),
                        customSelector(),
                      ],

                      const SizedBox(height: 18),
                      Divider(color: borderColor),
                      const SizedBox(height: 5),

                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Optional target',
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Set a measurable goal for this step.',
                                  style: TextStyle(
                                    color: secondaryColor,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: goalOn,
                            activeTrackColor: AppColors.primary,
                            onChanged: (v) => refresh(() => goalOn = v),
                          ),
                        ],
                      ),

                      if (goalOn) ...[
                        const SizedBox(height: 9),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: target,
                                keyboardType: const TextInputType.numberWithOptions(
                                  decimal: true,
                                ),
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 12,
                                ),
                                decoration: inputDecoration(
                                  'e.g. 10',
                                  Icons.flag_rounded,
                                ).copyWith(labelText: 'Target'),
                              ),
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: TextField(
                                controller: unit,
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 12,
                                ),
                                decoration: inputDecoration(
                                  'e.g. pages',
                                  Icons.straighten_rounded,
                                ).copyWith(labelText: 'Unit'),
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 13),
                      Divider(color: borderColor),
                      const SizedBox(height: 5),

                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Subtask reminder',
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  'Get notified about this step.',
                                  style: TextStyle(
                                    color: secondaryColor,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            value: reminderOn,
                            activeTrackColor: AppColors.primary,
                            onChanged: (v) => refresh(() => reminderOn = v),
                          ),
                        ],
                      ),

                      if (reminderOn) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: fieldColor,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(color: borderColor),
                          ),
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              'Reminder time',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              reminderTime.format(ctx),
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.access_time_rounded,
                              color: AppColors.primary,
                            ),
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: ctx,
                                initialTime: reminderTime,
                              );
                              if (picked != null) {
                                refresh(() => reminderTime = picked);
                              }
                            },
                          ),
                        ),
                        const SizedBox(height: 9),
                        TextField(
                          controller: reminderMessage,
                          style: TextStyle(color: textColor, fontSize: 12),
                          decoration: inputDecoration(
                            'Time to complete your subtask',
                            Icons.notifications_none_rounded,
                          ).copyWith(labelText: 'Reminder message'),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: secondaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    if (name.text.trim().isEmpty) return;
                    if (frequency == 'Weekly' && days.isEmpty) return;
                    if (frequency == 'Monthly' && monthDates.isEmpty) return;
                    if (goalOn &&
                        (double.tryParse(target.text) == null ||
                            double.parse(target.text) <= 0 ||
                            unit.text.trim().isEmpty)) {
                      return;
                    }
                    Navigator.pop(dialogContext, true);
                  },
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text(
                    'Add subtask',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 11,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );

      if (result == true && mounted) {
        setState(() {
          subtasks.add({
            'name': TextEditingController(text: name.text.trim()),
            'description': TextEditingController(
              text: description.text.trim(),
            ),
            'frequency': frequency,
            'customFrequency': customFrequency,
            'days': days.toList()..sort(),
            'monthDates': monthDates.toList()..sort(),
            'goal': goalOn
                ? {
                    'target': double.tryParse(target.text),
                    'unit': unit.text.trim(),
                  }
                : null,
            'reminderEnabled': reminderOn,
            'reminderTime': reminderTime.format(context),
            'reminderMessage': reminderMessage.text.trim(),
          });
        });
      }

      name.dispose();
      description.dispose();
      target.dispose();
      unit.dispose();
      reminderMessage.dispose();
    }
  Widget buildDialogDays(Set<int> days, StateSetter refresh) {
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: List.generate(7, (i) {
        return FilterChip(
          label: Text(shortDays[i]),
          selected: days.contains(i),
          onSelected: (v) => refresh(() {
            v ? days.add(i) : days.remove(i);
          }),
        );
      }),
    );
  }


  Widget buildPriority() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How important is this habit?',
          style: TextStyle(color: secondaryColor, fontSize: 11),
        ),
        const SizedBox(height: 12), 
        Wrap(
          spacing: 8,
          runSpacing: 9,
          children: priorityColors.entries.map((entry) {
            final active = priority == entry.key;
            final color = entry.value;

            return InkWell(
              borderRadius: BorderRadius.circular(11),
              onTap: () => setState(() => priority = entry.key),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: active
                      ? color.withValues(alpha: .14)
                      : fieldColor,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: active ? color : borderColor,
                    width: active ? 1.4 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.flag_rounded,
                      color: color,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      entry.key,
                      style: TextStyle(
                        color: active ? color : textColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (active) ...[
                      const SizedBox(width: 5),
                      Icon(
                        Icons.check_circle_rounded,
                        color: color,
                        size: 14,
                      ),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget buildReminders() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(
            'Enable reminders',
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            'Get notified when it is time for your habit.',
            style: TextStyle(color: secondaryColor, fontSize: 10),
          ),
          value: reminderEnabled,
          onChanged: (v) => setState(() => reminderEnabled = v),
        ),
        if (reminderEnabled) ...[
          const Divider(height: 20),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Smart reminders',
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              'Make reminders more useful based on your activity.',
              style: TextStyle(color: secondaryColor, fontSize: 10),
            ),
            value: smartReminders,
            onChanged: (v) => setState(() => smartReminders = v),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Do not notify if completed',
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              'Skip notifications when this habit is already completed for the period.',
              style: TextStyle(color: secondaryColor, fontSize: 10),
            ),
            value: skipCompletedReminder,
            onChanged: (v) => setState(() => skipCompletedReminder = v),
          ),
          const SizedBox(height: 10),
          fieldLabel('YOUR REMINDERS'),
          const SizedBox(height: 10),
          if (reminders.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: fieldColor,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                'No reminders added yet.',
                textAlign: TextAlign.center,
                style: TextStyle(color: secondaryColor, fontSize: 11),
              ),
            ),
          ...reminders.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: fieldColor,
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Container(
                    width: 35,
                    height: 35,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.alarm_rounded,
                      color: AppColors.primary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['time'],
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '${item['repeat']}'
                          '${(item['message'] as String).isEmpty ? '' : ' · ${item['message']}'}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: secondaryColor,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => setState(() => reminders.removeAt(i)),
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.danger,
                      size: 19,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: addReminder,
              icon: const Icon(Icons.add_alarm_rounded, size: 18),
              label: const Text('Add new reminder'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> addReminder() async {
    final message = TextEditingController();
    TimeOfDay time = const TimeOfDay(hour: 8, minute: 0);
    String repeat = 'Daily';
    final Set<int> days = {0, 1, 2, 3, 4, 5, 6};

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          backgroundColor: surfaceColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: Text(
            'New reminder',
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  fieldLabel('REMINDER TIME'),
                  const SizedBox(height: 7),
                  InkWell(
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: ctx,
                        initialTime: time,
                      );
                      if (picked != null) refresh(() => time = picked);
                    },
                    child: Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: fieldColor,
                        borderRadius: BorderRadius.circular(11),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.access_time_rounded,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            time.format(context),
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.edit_outlined,
                            color: secondaryColor,
                            size: 17,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  fieldLabel('CUSTOM MESSAGE'),
                  const SizedBox(height: 7),
                  TextField(
                    controller: message,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'e.g. Time to drink water!',
                      filled: true,
                      fillColor: fieldColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  fieldLabel('REPEAT'),
                  const SizedBox(height: 8),
                  choiceChips(
                    ['Daily', 'Weekly', 'Monthly'],
                    repeat,
                    (v) => refresh(() => repeat = v),
                  ),
                  if (repeat == 'Weekly') ...[
                    const SizedBox(height: 12),
                    fieldLabel('SELECT DAYS'),
                    const SizedBox(height: 8),
                    buildDialogDays(days, refresh),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (repeat == 'Weekly' && days.isEmpty) return;
                Navigator.pop(ctx, {
                  'time': time.format(context),
                  'hour': time.hour,
                  'minute': time.minute,
                  'message': message.text.trim(),
                  'repeat': repeat,
                  'days': days.toList(),
                });
              },
              child: const Text('Add reminder'),
            ),
          ],
        ),
      ),
    );

    message.dispose();

    if (result != null && mounted) {
      setState(() => reminders.add(result));
    }
  }

  Widget buildCommitment() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  AppColors.primary.withValues(alpha: .23),
                  AppColors.darkCard,
                ]
              : [
                  const Color(0xFFF0EFF8),
                  const Color(0xFFFFF8FA),
                ],
        ),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: .25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: .13),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.handshake_rounded,
                  color: AppColors.primary,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'My Commitment',
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              const Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.primary,
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            commitmentText,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              height: 1.7,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                color: AppColors.primary,
                size: 13,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Automatically created from your goal and schedule.',
                  style: TextStyle(
                    color: secondaryColor,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 53,
      child: ElevatedButton(
        onPressed: saveHabit,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_rounded, size: 19),
            SizedBox(width: 8),
            Text(
              'Create Habit',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void saveHabit() {
    final name = nameController.text.trim();

    if (name.isEmpty) {
      showMessage('Please enter a habit name.');
      return;
    }

    if ((selectedFrequency == 'Weekly' ||
            selectedFrequency == 'Custom') &&
        selectedDays.isEmpty) {
      showMessage('Please select at least one habit day.');
      return;
    }

    if (selectedFrequency == 'Monthly' && selectedMonthDates.isEmpty) {
      showMessage('Please select at least one monthly date.');
      return;
    }

    if (useEndDate && endDate == null) {
      showMessage('Please select an end date.');
      return;
    }

    if (endDate != null && endDate!.isBefore(startDate)) {
      showMessage('End date cannot be before start date.');
      return;
    }

    if (!useEndDate &&
        daysController.text.trim().isNotEmpty &&
        (int.tryParse(daysController.text.trim()) ?? 0) <= 0) {
      showMessage('Enter a valid number of days.');
      return;
    }

    if (selectedType == HabitType.counter ||
        selectedType == HabitType.timer) {
      final goal = double.tryParse(goalController.text.trim());
      if (goal == null || goal <= 0) {
        showMessage('Please enter a valid goal.');
        return;
      }
      if (unitController.text.trim().isEmpty) {
        showMessage('Please enter a goal unit.');
        return;
      }
    }

    if (selectedType == HabitType.numeric &&
        goalController.text.trim().isNotEmpty &&
        (double.tryParse(goalController.text.trim()) == null ||
            double.parse(goalController.text.trim()) <= 0)) {
      showMessage('Please enter a valid numeric target.');
      return;
    }

    if (selectedType == HabitType.numeric &&
        valueController.text.trim().isNotEmpty &&
        double.tryParse(valueController.text.trim()) == null) {
      showMessage('Please enter a valid initial value.');
      return;
    }

    if (goalEnabled &&
        (double.tryParse(goalTargetController.text.trim()) == null ||
            goalUnitController.text.trim().isEmpty)) {
      showMessage('Enter a valid optional goal and unit.');
      return;
    }

    if (reminderEnabled && reminders.isEmpty) {
      showMessage('Add at least one reminder.');
      return;
    }

    final sortedMonthDates = selectedMonthDates.toList()..sort();

    final habit = {
      'name': name,
      'description': descriptionController.text.trim(),
      'type': typeName,
      'category': selectedCategory,
      'frequency': selectedFrequency,
      'days': selectedDays.toList(),
      'monthDates': sortedMonthDates,
      'color': selectedColor,
      'icon': selectedIcon.codePoint,
      'emoji': selectedEmoji,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'completionAfterDays': int.tryParse(daysController.text.trim()),
      'priority': priority,
      'commitment': commitmentText,
      'subtasks': subtasks.map((item) => {
        'name': (item['name'] as TextEditingController).text.trim(),
        'description':
            (item['description'] as TextEditingController).text.trim(),
        'frequency': item['frequency'],
        'customFrequency': item['customFrequency'],
        'days': item['days'],
        'monthDates': item['monthDates'],
        'goal': item['goal'],
        'reminderEnabled': item['reminderEnabled'],
        'reminderTime': item['reminderTime'],
        'reminderMessage': item['reminderMessage'],
      }).toList(),
      'optionalGoal': goalEnabled
          ? {
              'target': double.tryParse(goalTargetController.text.trim()),
              'unit': goalUnitController.text.trim(),
            }
          : null,
      'reminderEnabled': reminderEnabled,
      'smartReminders': smartReminders,
      'skipCompletedReminder': skipCompletedReminder,
      'reminders': reminders,
      'goal': selectedType == HabitType.checkOff ||
              selectedType == HabitType.daysSince
          ? null
          : double.tryParse(goalController.text.trim()),
      'unit': unitController.text.trim(),
      'increment': double.tryParse(incrementController.text) ?? 1,
      'timerMode': selectedType == HabitType.timer ? timerMode : null,
      'workMinutes': workMinutes,
      'breakMinutes': breakMinutes,
      'pomodoroCycles': pomodoroCycles,
      'lastResetDate': lastResetDate.toIso8601String(),
      'initialValue': double.tryParse(valueController.text.trim()),
      'isCompleted': false,
      'createdAt': DateTime.now().toIso8601String(),
    };

    Navigator.pop(context, habit);
  }
}
