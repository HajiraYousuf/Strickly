
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';

enum HabitType {
  checkOff,
  counter,
  timer,
  daysSince,
  numeric,
}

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

  HabitType selectedType = HabitType.checkOff;

  String selectedCategory = 'General';
  final List<String> categories = ['General'];

  String selectedFrequency = 'Daily';
  final Set<int> selectedDays = {0, 1, 2, 3, 4, 5, 6};

  String timerMode = 'Pomodoro';
  int workMinutes = 25;
  int breakMinutes = 5;
  int pomodoroCycles = 4;

  DateTime lastResetDate = DateTime.now();

  bool reminderEnabled = true;
  TimeOfDay reminderTime = const TimeOfDay(hour: 8, minute: 0);

  final weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  final habitColors = [
    const Color(0xFF72749A),
    const Color(0xFFF58EAE),
    const Color(0xFF80A99A),
    const Color(0xFFE9B76F),
    const Color(0xFF8CA8C7),
    const Color(0xFFB08EBE),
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

  Color selectedColor = AppColors.primary;
  IconData selectedIcon = Icons.water_drop_rounded;

  final List<Map<String, dynamic>> typeOptions = [
    {
      'type': HabitType.checkOff,
      'title': 'Check-off',
      'subtitle': 'Simple done or undo',
      'icon': Icons.check_circle_outline_rounded,
      'color': const Color(0xFF72749A),
    },
    {
      'type': HabitType.counter,
      'title': 'Counter',
      'subtitle': 'Track quantities',
      'icon': Icons.add_circle_outline_rounded,
      'color': const Color(0xFF80A99A),
    },
    {
      'type': HabitType.timer,
      'title': 'Timer / Focus',
      'subtitle': 'Track your time',
      'icon': Icons.timer_outlined,
      'color': const Color(0xFFE9B76F),
    },
    {
      'type': HabitType.daysSince,
      'title': 'Days Since',
      'subtitle': 'Track days between events',
      'icon': Icons.calendar_month_rounded,
      'color': const Color(0xFFF58EAE),
    },
    {
      'type': HabitType.numeric,
      'title': 'Measurement',
      'subtitle': 'Record daily values',
      'icon': Icons.show_chart_rounded,
      'color': const Color(0xFF8CA8C7),
    },
  ];

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    goalController.dispose();
    unitController.dispose();
    incrementController.dispose();
    valueController.dispose();
    super.dispose();
  }

  bool get isDark =>
      Theme.of(context).brightness == Brightness.dark;

  Color get textColor =>
      isDark ? AppColors.darkText : AppColors.lightText;

  Color get secondaryColor =>
      isDark ? AppColors.darkSecondary : AppColors.lightSecondary;

  Color get surfaceColor =>
      isDark ? AppColors.darkCard : Colors.white;

  Color get borderColor =>
      isDark ? AppColors.darkBorder : AppColors.lightBorder;

  Color get fieldColor =>
      isDark ? AppColors.darkSurface : const Color(0xFFF9F8FA);

  String get typeName {
    return switch (selectedType) {
      HabitType.checkOff => 'CHECK_OFF',
      HabitType.counter => 'COUNTER',
      HabitType.timer => 'TIMER',
      HabitType.daysSince => 'DAYS_SINCE',
      HabitType.numeric => 'NUMERIC',
    };
  }

  Future<void> addCategory() async {
    final controller = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: surfaceColor,
          title: Text(
            'Create category',
            style: TextStyle(color: textColor),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              hintText: 'e.g. Reading, Business...',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isNotEmpty) {
                  Navigator.pop(dialogContext, name);
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (result != null && result.trim().isNotEmpty) {
      final name = result.trim();

      setState(() {
        if (!categories.any(
          (item) => item.toLowerCase() == name.toLowerCase(),
        )) {
          categories.add(name);
        }

        selectedCategory = categories.firstWhere(
          (item) => item.toLowerCase() == name.toLowerCase(),
        );
      });
    }
  }

  Future<void> chooseReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: reminderTime,
    );

    if (picked != null) {
      setState(() => reminderTime = picked);
    }
  }

  Future<void> editLastResetDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: lastResetDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => lastResetDate = picked);
    }
  }

  void saveHabit() {
    final name = nameController.text.trim();

    if (name.isEmpty) {
      showMessage('Please enter a habit name.');
      return;
    }

    if (selectedFrequency == 'Custom' && selectedDays.isEmpty) {
      showMessage('Please select at least one day.');
      return;
    }

    final goal = double.tryParse(goalController.text.trim());

    if (selectedType == HabitType.counter ||
        selectedType == HabitType.timer) {
      if (goal == null || goal <= 0) {
        showMessage('Please enter a valid goal.');
        return;
      }
    }

    if (selectedType == HabitType.numeric &&
        valueController.text.trim().isNotEmpty &&
        double.tryParse(valueController.text.trim()) == null) {
      showMessage('Please enter a valid numeric value.');
      return;
    }

    final habit = {
      'name': name,
      'description': descriptionController.text.trim(),
      'type': typeName,
      'category': selectedCategory,
      'frequency': selectedFrequency,
      'days': selectedDays.toList(),
      'color': selectedColor,
      'icon': selectedIcon.codePoint,
      'reminderEnabled': reminderEnabled,
      'reminderTime': reminderTime.format(context),

      'goal': selectedType == HabitType.checkOff ||
              selectedType == HabitType.daysSince
          ? null
          : goal,

      'unit': unitController.text.trim(),
      'increment': double.tryParse(incrementController.text) ?? 1,

      'timerMode': selectedType == HabitType.timer
          ? timerMode
          : null,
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

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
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
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildIntro(),
                    const SizedBox(height: 25),

                    sectionTitle('Habit details'),
                    const SizedBox(height: 12),
                    buildDetails(),

                    const SizedBox(height: 25),
                    sectionTitle('Category'),
                    const SizedBox(height: 12),
                    buildCategories(),

                    const SizedBox(height: 25),
                    sectionTitle('Choose habit type'),
                    const SizedBox(height: 5),
                    Text(
                      'Select how you want to track this habit.',
                      style: TextStyle(
                        color: secondaryColor,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 13),
                    buildHabitTypes(),

                    const SizedBox(height: 14),
                    buildTypeConfiguration(),

                    const SizedBox(height: 25),
                    sectionTitle('Schedule'),
                    const SizedBox(height: 12),
                    buildSchedule(),

                    const SizedBox(height: 25),
                    sectionTitle('Reminder'),
                    const SizedBox(height: 12),
                    buildReminder(),

                    const SizedBox(height: 25),
                    sectionTitle('Appearance'),
                    const SizedBox(height: 12),
                    buildAppearance(),

                    const SizedBox(height: 28),
                    buildSaveButton(),

                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        'Small steps create big changes.',
                        style: TextStyle(
                          color: secondaryColor,
                          fontSize: 12,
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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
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
              fontWeight: FontWeight.w800,
              fontSize: 19,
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
        borderRadius: BorderRadius.circular(23),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF72749A),
            Color(0xFF555775),
          ],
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
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Icon(
            Icons.auto_awesome_rounded,
            color: Color(0xFFF58EAE),
            size: 43,
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: textColor,
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget fieldLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        color: textColor,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  BoxDecoration cardDecoration({Color? color}) {
    return BoxDecoration(
      color: color ?? surfaceColor,
      borderRadius: BorderRadius.circular(19),
      border: Border.all(color: borderColor, width: 0.8),
    );
  }

  Widget buildDetails() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          fieldLabel('Habit name'),
          const SizedBox(height: 8),
          TextField(
            controller: nameController,
            style: TextStyle(color: textColor, fontSize: 14),
            decoration: inputDecoration(
              'e.g. Drink more water',
              Icons.edit_rounded,
            ),
          ),
          const SizedBox(height: 17),
          fieldLabel('Description (optional)'),
          const SizedBox(height: 8),
          TextField(
            controller: descriptionController,
            maxLines: 2,
            style: TextStyle(color: textColor, fontSize: 14),
            decoration: inputDecoration(
              'Write a little about this habit...',
              Icons.notes_rounded,
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: secondaryColor, fontSize: 12),
      prefixIcon: Icon(icon, size: 19, color: AppColors.primary),
      filled: true,
      fillColor: fieldColor,
      contentPadding: const EdgeInsets.all(14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: AppColors.primary,
          width: 1.4,
        ),
      ),
    );
  }

  Widget buildCategories() {
    return Wrap(
      spacing: 9,
      runSpacing: 9,
      children: [
        ...categories.map((category) {
          final selected = selectedCategory == category;

          return ChoiceChip(
            label: Text(category),
            selected: selected,
            showCheckmark: false,
            onSelected: (_) {
              setState(() => selectedCategory = category);
            },
            selectedColor: AppColors.primary,
            backgroundColor: surfaceColor,
            side: BorderSide(
              color: selected ? AppColors.primary : borderColor,
            ),
            labelStyle: TextStyle(
              color: selected ? Colors.white : textColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          );
        }),
        ActionChip(
          avatar: const Icon(
            Icons.add_rounded,
            size: 17,
            color: AppColors.primary,
          ),
          label: const Text('New category'),
          onPressed: addCategory,
          backgroundColor: AppColors.accent.withValues(alpha: 0.13),
          side: BorderSide.none,
          labelStyle: const TextStyle(
            color: AppColors.primary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

 
Widget buildHabitTypes() {
  return Wrap(
    spacing: 9,
    runSpacing: 10,
    children: typeOptions.map((option) {
      final type = option['type'] as HabitType;
      final selected = selectedType == type;
      final color = option['color'] as Color;

      return InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: () {
          setState(() => selectedType = type);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 11,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary
                : surfaceColor,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : borderColor,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                option['icon'] as IconData,
                size: 17,
                color: selected ? Colors.white : color,
              ),
              const SizedBox(width: 7),
              Text(
                option['title'] as String,
                style: TextStyle(
                  color: selected ? Colors.white : textColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 5),
                const Icon(
                  Icons.check_rounded,
                  size: 15,
                  color: Colors.white,
                ),
              ],
            ],
          ),
        ),
      );
    }).toList(),
  );
}


  Widget buildTypeConfiguration() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: Container(
        key: ValueKey(selectedType),
        width: double.infinity,
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(
            alpha: isDark ? 0.15 : 0.07,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.25),
          ),
        ),
        child: switch (selectedType) {
          HabitType.checkOff => buildCheckOffConfig(),
          HabitType.counter => buildCounterConfig(),
          HabitType.timer => buildTimerConfig(),
          HabitType.daysSince => buildDaysSinceConfig(),
          HabitType.numeric => buildNumericConfig(),
        },
      ),
    );
  }

  Widget configHeading(
    String title,
    String subtitle,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 23),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  color: secondaryColor,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildCheckOffConfig() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        configHeading(
          'Simple tracking',
          'Complete your habit once when you finish it.',
          Icons.check_circle_outline_rounded,
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            const Icon(
              Icons.radio_button_unchecked,
              color: AppColors.primary,
              size: 20,
            ),
            const SizedBox(width: 9),
            Text(
              'Done / Undo',
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            const Icon(
              Icons.check_circle,
              color: AppColors.success,
              size: 20,
            ),
            const SizedBox(width: 5),
            Text(
              'Completed',
              style: TextStyle(
                color: secondaryColor,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget buildCounterConfig() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        configHeading(
          'Counter settings',
          'Set a target and increase your progress.',
          Icons.add_circle_outline_rounded,
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: buildSmallField(
                'Daily goal',
                goalController,
                '8',
                keyboard: TextInputType.number,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: buildSmallField(
                'Unit',
                unitController,
                'glasses',
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        buildSmallField(
          'Increment per tap',
          incrementController,
          '1',
          keyboard: TextInputType.number,
        ),
        const SizedBox(height: 12),
        exampleBox('Example: 0 / 8 glasses  •  +1 each tap'),
      ],
    );
  }

  Widget buildTimerConfig() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        configHeading(
          'Timer settings',
          'Choose how you want to track your time.',
          Icons.timer_outlined,
        ),
        const SizedBox(height: 17),
        fieldLabel('Timer mode'),
        const SizedBox(height: 9),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            'Pomodoro',
            'Stopwatch',
            'Countdown',
          ].map((mode) {
            final selected = timerMode == mode;

            return ChoiceChip(
              label: Text(mode),
              selected: selected,
              showCheckmark: false,
              onSelected: (_) => setState(() => timerMode = mode),
              selectedColor: AppColors.primary,
              backgroundColor: surfaceColor,
              side: BorderSide(
                color: selected ? AppColors.primary : borderColor,
              ),
              labelStyle: TextStyle(
                color: selected ? Colors.white : textColor,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 17),
        if (timerMode == 'Pomodoro') ...[
          Row(
            children: [
              Expanded(
                child: buildNumberStepper(
                  'Work minutes',
                  workMinutes,
                  (value) => setState(() => workMinutes = value),
                  min: 1,
                  max: 180,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: buildNumberStepper(
                  'Break minutes',
                  breakMinutes,
                  (value) => setState(() => breakMinutes = value),
                  min: 1,
                  max: 60,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          buildNumberStepper(
            'Pomodoro cycles',
            pomodoroCycles,
            (value) => setState(() => pomodoroCycles = value),
            min: 1,
            max: 12,
          ),
          const SizedBox(height: 13),
          exampleBox(
            '$workMinutes min work  •  $breakMinutes min break  •  $pomodoroCycles cycles',
          ),
        ] else ...[
          fieldLabel(
            timerMode == 'Stopwatch'
                ? 'Daily target (optional)'
                : 'Countdown goal',
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: buildSmallField(
                  'Minutes',
                  goalController,
                  timerMode == 'Stopwatch' ? '30' : '25',
                  keyboard: TextInputType.number,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: buildSmallField(
                  'Unit',
                  unitController,
                  'minutes',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          exampleBox(
            timerMode == 'Stopwatch'
                ? 'Start, pause and stop the timer. Track elapsed time.'
                : 'Count down from your target until the timer finishes.',
          ),
        ],
      ],
    );
  }

  Widget buildDaysSinceConfig() {
    final difference = DateTime.now()
        .difference(DateTime(
          lastResetDate.year,
          lastResetDate.month,
          lastResetDate.day,
        ))
        .inDays;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        configHeading(
          'Days since settings',
          'Track how many days have passed since an event.',
          Icons.calendar_month_rounded,
        ),
        const SizedBox(height: 17),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(
                '$difference',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                difference == 1 ? 'DAY SINCE' : 'DAYS SINCE',
                style: TextStyle(
                  color: secondaryColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Last event: ${lastResetDate.day}/${lastResetDate.month}/${lastResetDate.year}',
                style: TextStyle(
                  color: secondaryColor,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 13),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  setState(() => lastResetDate = DateTime.now());
                },
                icon: const Icon(Icons.restart_alt_rounded, size: 17),
                label: const Text('Reset today'),
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: editLastResetDate,
                icon: const Icon(Icons.edit_calendar_rounded, size: 17),
                label: const Text('Edit date'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        exampleBox(
          'Reset today records a new event. Edit date lets you correct the last event date.',
        ),
      ],
    );
  }

  Widget buildNumericConfig() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        configHeading(
          'Measurement settings',
          'Record a value instead of counting taps.',
          Icons.show_chart_rounded,
        ),
        const SizedBox(height: 17),
        Row(
          children: [
            Expanded(
              child: buildSmallField(
                'Unit',
                unitController,
                'kg',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: buildSmallField(
                'Target (optional)',
                goalController,
                '60',
                keyboard: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        fieldLabel('Initial value (optional)'),
        const SizedBox(height: 8),
        TextField(
          controller: valueController,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          style: TextStyle(color: textColor, fontSize: 13),
          decoration: inputDecoration(
            'Enter today’s measurement',
            Icons.monitor_weight_outlined,
          ),
        ),
        const SizedBox(height: 12),
        exampleBox(
          'Example: Weight → 62.5 kg. Record a new value each day.',
        ),
      ],
    );
  }

  Widget buildSmallField(
    String label,
    TextEditingController controller,
    String hint, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fieldLabel(label),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboard,
          style: TextStyle(
            color: textColor,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: secondaryColor,
              fontSize: 12,
            ),
            filled: true,
            fillColor: surfaceColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 13,
            ),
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
              borderSide: const BorderSide(
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildNumberStepper(
    String label,
    int value,
    ValueChanged<int> onChanged, {
    required int min,
    required int max,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        fieldLabel(label),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 5,
          ),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: value > min
                    ? () => onChanged(value - 1)
                    : null,
                icon: const Icon(Icons.remove_rounded, size: 18),
              ),
              Expanded(
                child: Text(
                  '$value',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: value < max
                    ? () => onChanged(value + 1)
                    : null,
                icon: const Icon(Icons.add_rounded, size: 18),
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
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.lightbulb_outline_rounded,
            color: AppColors.primary,
            size: 17,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: textColor,
                fontSize: 10,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSchedule() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How often do you want to do it?',
            style: TextStyle(
              color: secondaryColor,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: ['Daily', 'Weekly', 'Custom'].map((frequency) {
              final selected = selectedFrequency == frequency;

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedFrequency = frequency;

                        if (frequency == 'Daily') {
                          selectedDays
                            ..clear()
                            ..addAll([0, 1, 2, 3, 4, 5, 6]);
                        } else if (frequency == 'Weekly') {
                          selectedDays
                            ..clear()
                            ..add(0);
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary
                            : fieldColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        frequency,
                        style: TextStyle(
                          color: selected ? Colors.white : textColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (selectedFrequency != 'Daily') ...[
            const SizedBox(height: 17),
            fieldLabel('Choose your days'),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (index) {
                final selected = selectedDays.contains(index);

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (selected) {
                        selectedDays.remove(index);
                      } else {
                        selectedDays.add(index);
                      }
                    });
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.accent
                          : fieldColor,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      weekdays[index],
                      style: TextStyle(
                        color: selected ? Colors.white : textColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }

  Widget buildReminder() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily reminder',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  reminderEnabled
                      ? reminderTime.format(context)
                      : 'Reminder disabled',
                  style: TextStyle(
                    color: secondaryColor,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (reminderEnabled)
            IconButton(
              onPressed: chooseReminderTime,
              icon: const Icon(
                Icons.access_time_rounded,
                color: AppColors.primary,
              ),
            ),
          Switch.adaptive(
            value: reminderEnabled,
            activeTrackColor: AppColors.primary,
            onChanged: (value) {
              setState(() => reminderEnabled = value);
            },
          ),
        ],
      ),
    );
  }

  Widget buildAppearance() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          fieldLabel('Choose an icon'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: habitIcons.map((icon) {
              final selected = selectedIcon == icon;

              return GestureDetector(
                onTap: () => setState(() => selectedIcon = icon),
                child: Container(
                  width: 41,
                  height: 41,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.primary.withValues(alpha: 0.15)
                        : fieldColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: selected
                          ? AppColors.primary
                          : Colors.transparent,
                    ),
                  ),
                  child: Icon(
                    icon,
                    color: selected ? AppColors.primary : secondaryColor,
                    size: 20,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 21),
          fieldLabel('Choose a color'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 13,
            children: habitColors.map((color) {
              final selected = selectedColor == color;

              return GestureDetector(
                onTap: () => setState(() => selectedColor = color),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: selected
                        ? Border.all(color: textColor, width: 2.5)
                        : null,
                  ),
                  child: selected
                      ? const Icon(
                          Icons.check_rounded,
                          color: Colors.white,
                          size: 17,
                        )
                      : null,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: saveHabit,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_rounded),
            SizedBox(width: 8),
            Text(
              'Create Habit',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
