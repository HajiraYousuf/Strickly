
import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  final Map<String, dynamic> _settings = {
    'theme': 'System',
    'language': 'English',
    'fontSize': 'Medium',
    'firstDay': 'Monday',
    'goalBreakdown': 'Flexible',
    'goalReview': true,
    'weeklyPlanningDay': 'Sunday',
    'streakFreeze': true,
    'graceDays': 1,
    'missedHabit': 'Keep as missed',
    'resetTime': '04:00 AM',
    'defaultPriority': 'Medium',
    'taskView': 'List',
    'showCompleted': true,
    'overdueTasks': 'Move to today',
    'habitReminders': true,
    'todoReminders': true,
    'morningReminder': false,
    'eveningReminder': false,
    'journalReminder': false,
    'smartNotifications': true,
    'focusDuration': 25,
    'shortBreak': 5,
    'longBreak': 15,
    'autoBreak': false,
    'focusSound': true,
    'moodTracking': true,
    'reflectionReminder': true,
    'weeklyReview': true,
    'monthlyReview': true,
    'appLock': false,
    'biometric': false,
    'sync': false,
    'backup': true,
  };

  final List<_SettingsSection> _sections = [
    _SettingsSection(
      title: 'ACCOUNT & SYNC',
      subtitle: 'Manage your account and data synchronization',
      icon: Icons.cloud_sync_outlined,
      items: [
        _SettingItem(
          title: 'Profile & Account',
          subtitle: 'Manage your personal information',
          icon: Icons.person_outline_rounded,
        ),
        _SettingItem(
          title: 'Sync across devices',
          subtitle: 'Keep your Strickly data synchronized',
          icon: Icons.sync_rounded,
        ),
        _SettingItem(
          title: 'Backup status',
          subtitle: 'Manage your cloud backups',
          icon: Icons.cloud_done_outlined,
        ),
      ],
    ),
    _SettingsSection(
      title: 'APPEARANCE',
      subtitle: 'Customize how Strickly looks',
      icon: Icons.palette_outlined,
      items: [
        _SettingItem(
          title: 'App theme',
          subtitle: 'Choose light, dark or system theme',
          icon: Icons.dark_mode_outlined,
          settingKey: 'theme',
          options: ['Light', 'Dark', 'System'],
        ),
        _SettingItem(
          title: 'Language',
          subtitle: 'Choose your preferred language',
          icon: Icons.language_rounded,
          settingKey: 'language',
          options: ['English', 'Somali', 'Arabic'],
        ),
        _SettingItem(
          title: 'Font size',
          subtitle: 'Adjust text size',
          icon: Icons.text_fields_rounded,
          settingKey: 'fontSize',
          options: ['Small', 'Medium', 'Large'],
        ),
        _SettingItem(
          title: 'First day of week',
          subtitle: 'Set your calendar starting day',
          icon: Icons.calendar_month_outlined,
          settingKey: 'firstDay',
          options: ['Monday', 'Sunday', 'Saturday'],
        ),
      ],
    ),
    _SettingsSection(
      title: 'GOALS & PLANNING',
      subtitle: 'Control your long-term planning system',
      icon: Icons.flag_outlined,
      items: [
        _SettingItem(
          title: 'Goal hierarchy',
          subtitle: 'Yearly → Quarterly → Monthly → Weekly',
          icon: Icons.account_tree_outlined,
          settingKey: 'goalBreakdown',
          options: ['Flexible', 'Automatic', 'Manual'],
        ),
        _SettingItem(
          title: 'Weekly planning day',
          subtitle: 'Choose when to plan your week',
          icon: Icons.event_note_outlined,
          settingKey: 'weeklyPlanningDay',
          options: [
            'Monday', 'Tuesday', 'Wednesday', 'Thursday',
            'Friday', 'Saturday', 'Sunday'
          ],
        ),
        _SettingItem(
          title: 'Goal review reminders',
          subtitle: 'Get reminders to review your goals',
          icon: Icons.notifications_active_outlined,
          settingKey: 'goalReview',
          isSwitch: true,
        ),
      ],
    ),
    _SettingsSection(
      title: 'HABIT SYSTEM',
      subtitle: 'Customize your daily habit tracking',
      icon: Icons.repeat_rounded,
      items: [
        _SettingItem(
          title: 'Daily reset time',
          subtitle: 'When your new habit day begins',
          icon: Icons.restart_alt_rounded,
          settingKey: 'resetTime',
          options: ['12:00 AM', '02:00 AM', '04:00 AM', '05:00 AM'],
        ),
        _SettingItem(
          title: 'Streak freeze',
          subtitle: 'Allow protection for interrupted streaks',
          icon: Icons.ac_unit_rounded,
          settingKey: 'streakFreeze',
          isSwitch: true,
        ),
        _SettingItem(
          title: 'Grace days',
          subtitle: 'Number of flexible missed days',
          icon: Icons.event_available_outlined,
          settingKey: 'graceDays',
          options: ['0', '1', '2', '3'],
        ),
        _SettingItem(
          title: 'Missed habit behavior',
          subtitle: 'Choose how missed habits are handled',
          icon: Icons.history_rounded,
          settingKey: 'missedHabit',
          options: [
            'Keep as missed',
            'Allow backdating',
            'Skip without breaking streak',
          ],
        ),
      ],
    ),
    _SettingsSection(
      title: 'SMART PLANNER',
      subtitle: 'Set your default task preferences',
      icon: Icons.checklist_rounded,
      items: [
        _SettingItem(
          title: 'Default task priority',
          subtitle: 'Priority for newly created tasks',
          icon: Icons.flag_outlined,
          settingKey: 'defaultPriority',
          options: ['None', 'Low', 'Medium', 'High'],
        ),
        _SettingItem(
          title: 'Default task view',
          subtitle: 'Choose how your tasks appear',
          icon: Icons.view_agenda_outlined,
          settingKey: 'taskView',
          options: ['List', 'Board', 'Calendar'],
        ),
        _SettingItem(
          title: 'Show completed tasks',
          subtitle: 'Keep completed tasks visible',
          icon: Icons.task_alt_rounded,
          settingKey: 'showCompleted',
          isSwitch: true,
        ),
        _SettingItem(
          title: 'Overdue task behavior',
          subtitle: 'Choose what happens to overdue tasks',
          icon: Icons.schedule_rounded,
          settingKey: 'overdueTasks',
          options: [
            'Keep overdue',
            'Move to today',
            'Ask me',
          ],
        ),
      ],
    ),
    _SettingsSection(
      title: 'NOTIFICATIONS & REMINDERS',
      subtitle: 'Choose what Strickly reminds you about',
      icon: Icons.notifications_none_rounded,
      items: [
        _SettingItem(
          title: 'Habit reminders',
          subtitle: 'Reminders for your daily habits',
          icon: Icons.repeat_rounded,
          settingKey: 'habitReminders',
          isSwitch: true,
        ),
        _SettingItem(
          title: 'Todo reminders',
          subtitle: 'Reminders for your tasks',
          icon: Icons.check_circle_outline_rounded,
          settingKey: 'todoReminders',
          isSwitch: true,
        ),
        _SettingItem(
          title: 'Morning motivation',
          subtitle: 'Start your day with a reminder',
          icon: Icons.wb_sunny_outlined,
          settingKey: 'morningReminder',
          isSwitch: true,
        ),
        _SettingItem(
          title: 'Evening reminder',
          subtitle: 'Remember to review your day',
          icon: Icons.nightlight_outlined,
          settingKey: 'eveningReminder',
          isSwitch: true,
        ),
        _SettingItem(
          title: 'Journal reminder',
          subtitle: 'Make time for daily reflection',
          icon: Icons.menu_book_outlined,
          settingKey: 'journalReminder',
          isSwitch: true,
        ),
        _SettingItem(
          title: 'Smart notifications',
          subtitle: 'Avoid reminders for completed items',
          icon: Icons.auto_awesome_outlined,
          settingKey: 'smartNotifications',
          isSwitch: true,
        ),
      ],
    ),
    _SettingsSection(
      title: 'FOCUS & DEEP WORK',
      subtitle: 'Build your distraction-free environment',
      icon: Icons.timer_outlined,
      items: [
        _SettingItem(
          title: 'Focus duration',
          subtitle: 'Default focus session length',
          icon: Icons.timer_rounded,
          settingKey: 'focusDuration',
          options: ['15', '20', '25', '30', '45', '60', '90'],
          suffix: 'min',
        ),
        _SettingItem(
          title: 'Short break',
          subtitle: 'Duration of short breaks',
          icon: Icons.coffee_outlined,
          settingKey: 'shortBreak',
          options: ['3', '5', '10', '15'],
          suffix: 'min',
        ),
        _SettingItem(
          title: 'Long break',
          subtitle: 'Duration of long breaks',
          icon: Icons.self_improvement_outlined,
          settingKey: 'longBreak',
          options: ['10', '15', '20', '30'],
          suffix: 'min',
        ),
        _SettingItem(
          title: 'Auto-start breaks',
          subtitle: 'Start breaks automatically after focus',
          icon: Icons.play_circle_outline_rounded,
          settingKey: 'autoBreak',
          isSwitch: true,
        ),
        _SettingItem(
          title: 'Focus sounds',
          subtitle: 'Play sounds during focus sessions',
          icon: Icons.volume_up_outlined,
          settingKey: 'focusSound',
          isSwitch: true,
        ),
        _SettingItem(
          title: 'App blocker',
          subtitle: 'Manage distracting apps and websites',
          icon: Icons.block_outlined,
        ),
      ],
    ),
    _SettingsSection(
      title: 'JOURNAL & WELLBEING',
      subtitle: 'Make reflection part of your routine',
      icon: Icons.menu_book_outlined,
      items: [
        _SettingItem(
          title: 'Mood tracking',
          subtitle: 'Track your daily emotions',
          icon: Icons.mood_outlined,
          settingKey: 'moodTracking',
          isSwitch: true,
        ),
        _SettingItem(
          title: 'Daily reflection',
          subtitle: 'Get reminders to reflect on your day',
          icon: Icons.edit_note_rounded,
          settingKey: 'reflectionReminder',
          isSwitch: true,
        ),
        _SettingItem(
          title: 'Journal privacy',
          subtitle: 'Manage privacy for your journal entries',
          icon: Icons.lock_outline_rounded,
        ),
      ],
    ),
    _SettingsSection(
      title: 'PERSONAL GROWTH',
      subtitle: 'Review your progress and achievements',
      icon: Icons.trending_up_rounded,
      items: [
        _SettingItem(
          title: 'Weekly review',
          subtitle: 'Review your habits, goals and tasks',
          icon: Icons.calendar_view_week_outlined,
          settingKey: 'weeklyReview',
          isSwitch: true,
        ),
        _SettingItem(
          title: 'Monthly review',
          subtitle: 'Reflect on your monthly progress',
          icon: Icons.calendar_month_outlined,
          settingKey: 'monthlyReview',
          isSwitch: true,
        ),
        _SettingItem(
          title: 'Personal milestones',
          subtitle: 'View and manage your achievements',
          icon: Icons.emoji_events_outlined,
        ),
      ],
    ),
    _SettingsSection(
      title: 'HABITS & ORGANIZATION',
      subtitle: 'Keep your workspace organized',
      icon: Icons.folder_open_outlined,
      items: [
        _SettingItem(
          title: 'Habit folders',
          subtitle: 'Manage your habit folders',
          icon: Icons.folder_outlined,
        ),
        _SettingItem(
          title: 'Manage categories',
          subtitle: 'Create and organize categories',
          icon: Icons.category_outlined,
        ),
        _SettingItem(
          title: 'Reorder habits',
          subtitle: 'Customize your habit order',
          icon: Icons.reorder_rounded,
        ),
        _SettingItem(
          title: 'Vacation mode',
          subtitle: 'Temporarily pause habit expectations',
          icon: Icons.beach_access_outlined,
        ),
      ],
    ),
    _SettingsSection(
      title: 'PRIVACY & SECURITY',
      subtitle: 'Keep your personal information safe',
      icon: Icons.shield_outlined,
      items: [
        _SettingItem(
          title: 'App lock',
          subtitle: 'Require authentication to open Strickly',
          icon: Icons.lock_outline_rounded,
          settingKey: 'appLock',
          isSwitch: true,
        ),
        _SettingItem(
          title: 'Biometric authentication',
          subtitle: 'Use fingerprint or face authentication',
          icon: Icons.fingerprint_rounded,
          settingKey: 'biometric',
          isSwitch: true,
        ),
      ],
    ),
    _SettingsSection(
      title: 'DATA MANAGEMENT',
      subtitle: 'Manage your Strickly information',
      icon: Icons.storage_outlined,
      items: [
        _SettingItem(
          title: 'Export data',
          subtitle: 'Download a copy of your information',
          icon: Icons.file_download_outlined,
        ),
        _SettingItem(
          title: 'Import data',
          subtitle: 'Restore information from a backup',
          icon: Icons.file_upload_outlined,
        ),
        _SettingItem(
          title: 'Archived items',
          subtitle: 'View archived habits and tasks',
          icon: Icons.archive_outlined,
        ),
        _SettingItem(
          title: 'Backup',
          subtitle: 'Manage your backup preferences',
          icon: Icons.backup_outlined,
          settingKey: 'backup',
          isSwitch: true,
        ),
      ],
    ),
    _SettingsSection(
      title: 'ABOUT & SUPPORT',
      subtitle: 'Information and help',
      icon: Icons.info_outline_rounded,
      items: [
        _SettingItem(
          title: 'App version & changelog',
          subtitle: 'Version 1.0.0',
          icon: Icons.system_update_outlined,
        ),
        _SettingItem(
          title: 'Privacy policy',
          subtitle: 'Learn how your data is handled',
          icon: Icons.privacy_tip_outlined,
        ),
        _SettingItem(
          title: 'Contact support',
          subtitle: 'Get help with Strickly',
          icon: Icons.support_agent_rounded,
        ),
      ],
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_SettingsSection> get _filteredSections {
    if (_searchQuery.trim().isEmpty) return _sections;

    final query = _searchQuery.toLowerCase();

    return _sections.map((section) {
      final items = section.items.where((item) {
        return item.title.toLowerCase().contains(query) ||
            item.subtitle.toLowerCase().contains(query) ||
            section.title.toLowerCase().contains(query);
      }).toList();

      return _SettingsSection(
        title: section.title,
        subtitle: section.subtitle,
        icon: section.icon,
        items: items,
      );
    }).where((section) => section.items.isNotEmpty).toList();
  }

  Color get _primary => Theme.of(context).colorScheme.primary;

  Color get _muted =>
      Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);

  Color get _cardColor =>
      Theme.of(context).cardTheme.color ??
      Theme.of(context).colorScheme.surface;

  void _updateSetting(String key, dynamic value) {
    setState(() => _settings[key] = value);
  }

  Future<void> _selectOption(
    String key,
    String title,
    List<String> options,
  ) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: _cardColor,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 16),
                ...options.map((option) {
                  final isSelected = _settings[key].toString() == option;

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(option),
                    trailing: isSelected
                        ? Icon(Icons.check_circle_rounded, color: _primary)
                        : null,
                    onTap: () => Navigator.pop(sheetContext, option),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null) {
      _updateSetting(
        key,
        int.tryParse(selected) ?? selected,
      );
    }
  }

  Future<void> _openItem(
    _SettingItem item,
    _SettingsSection section,
  ) async {
    if (item.settingKey != null && item.isSwitch) {
      final key = item.settingKey!;
      _updateSetting(key, !(_settings[key] as bool? ?? false));
      return;
    }

    if (item.settingKey != null && item.options != null) {
      await _selectOption(
        item.settingKey!,
        item.title,
        item.options!,
      );
      return;
    }

    _openDetail(item, section);
  }

  void _openDetail(_SettingItem item, _SettingsSection section) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _SettingDetailScreen(
          item: item,
          section: section,
          settings: _settings,
          onChanged: (key, value) {
            _updateSetting(key, value);
          },
          onSelect: (key, title, options) {
            _selectOption(key, title, options);
          },
        ),
      ),
    );
  }

  Widget _buildAccountCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _primary.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _primary.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: _primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(Icons.person_outline_rounded, color: _primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Strickly account',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Sign in to sync your progress across devices.',
                  style: TextStyle(color: _muted, fontSize: 12),
                ),
              ],
            ),
          ),
          Icon(Icons.arrow_forward_ios_rounded, size: 15, color: _muted),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _searchQuery = value),
      decoration: InputDecoration(
        hintText: 'Search settings...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _searchQuery = '');
                },
              )
            : null,
        filled: true,
        fillColor: _cardColor,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildSection(_SettingsSection section) {
    if (section.items.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10, top: 20),
          child: Row(
            children: [
              Icon(section.icon, size: 17, color: _primary),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  section.title,
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.15,
                    fontWeight: FontWeight.w800,
                    color: _muted,
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              for (int i = 0; i < section.items.length; i++) ...[
                _buildSettingTile(section.items[i], section),
                if (i != section.items.length - 1)
                  Divider(
                    height: 1,
                    indent: 58,
                    endIndent: 14,
                    color: Theme.of(context)
                        .dividerColor
                        .withValues(alpha: 0.5),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSettingTile(
    _SettingItem item,
    _SettingsSection section,
  ) {
    final key = item.settingKey;
    final currentValue = key == null ? null : _settings[key];

    return ListTile(
      onTap: () => _openItem(item, section),
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
      leading: Container(
        height: 38,
        width: 38,
        decoration: BoxDecoration(
          color: _primary.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(item.icon, color: _primary, size: 19),
      ),
      title: Text(
        item.title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        item.subtitle,
        style: TextStyle(fontSize: 11, color: _muted),
      ),
      trailing: item.isSwitch && key != null
          ? Switch.adaptive(
              value: currentValue as bool? ?? false,
              onChanged: (value) => _updateSetting(key, value),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (key != null && currentValue != null)
                  Text(
                    '${currentValue is int ? currentValue : currentValue}'
                    '${item.suffix == null ? '' : ' ${item.suffix}'}',
                    style: TextStyle(
                      fontSize: 11,
                      color: _muted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                const SizedBox(width: 7),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: _muted,
                ),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sections = _filteredSections;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
          children: [
            _buildSearch(),
            if (_searchQuery.isEmpty) ...[
              const SizedBox(height: 20),
              _buildAccountCard(),
            ],
            if (sections.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 70),
                child: Column(
                  children: [
                    Icon(Icons.search_off_rounded, size: 42, color: _muted),
                    const SizedBox(height: 12),
                    const Text(
                      'No settings found',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Try another search term.',
                      style: TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ),
              )
            else
              ...sections.map(_buildSection),
            const SizedBox(height: 30),
            Center(
              child: Column(
                children: [
                  Text(
                    'Strickly',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: _primary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Made for your growth ♡',
                    style: TextStyle(fontSize: 11, color: _muted),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Version 1.0.0',
                    style: TextStyle(fontSize: 10, color: _muted),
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

// ------------------------------------------------------------
// SETTING DETAIL SCREEN
// ------------------------------------------------------------

class _SettingDetailScreen extends StatelessWidget {
  final _SettingItem item;
  final _SettingsSection section;
  final Map<String, dynamic> settings;
  final Function(String, dynamic) onChanged;
  final Function(String, String, List<String>) onSelect;

  const _SettingDetailScreen({
    required this.item,
    required this.section,
    required this.settings,
    required this.onChanged,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final key = item.settingKey;

    return Scaffold(
      appBar: AppBar(
        title: Text(item.title),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: primary.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Icon(item.icon, color: primary, size: 30),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.subtitle,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          Text(
            section.title,
            style: TextStyle(
              color: primary,
              fontSize: 11,
              letterSpacing: 1,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          if (key != null && item.isSwitch)
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(item.title),
              subtitle: Text(item.subtitle),
              value: settings[key] as bool? ?? false,
              onChanged: (value) => onChanged(key, value),
            )
          else if (key != null && item.options != null)
            ...item.options!.map((option) {
              final selected = settings[key].toString() == option;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(option),
                trailing: selected
                    ? Icon(Icons.check_circle_rounded, color: primary)
                    : null,
                onTap: () => onSelect(key, item.title, item.options!),
              );
            })
          else
            _buildActionContent(context),
        ],
      ),
    );
  }

  Widget _buildActionContent(BuildContext context) {
    final actions = _detailActions[item.title];

    if (actions == null) {
      return Text(
        'This setting will be available when its feature is connected.',
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }

    return Column(
      children: actions.map((action) {
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(action.icon),
          title: Text(action.title),
          subtitle: action.subtitle == null ? null : Text(action.subtitle!),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${action.title} will be available soon.'),
              ),
            );
          },
        );
      }).toList(),
    );
  }
}

// ------------------------------------------------------------
// MODELS
// ------------------------------------------------------------

class _SettingsSection {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<_SettingItem> items;

  const _SettingsSection({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.items,
  });
}

class _SettingItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? settingKey;
  final bool isSwitch;
  final List<String>? options;
  final String? suffix;

  const _SettingItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.settingKey,
    this.isSwitch = false,
    this.options,
    this.suffix,
  });
}

class _DetailAction {
  final String title;
  final String? subtitle;
  final IconData icon;

  const _DetailAction(this.title, this.icon, {this.subtitle});
}

const Map<String, List<_DetailAction>> _detailActions = {
  'Profile & Account': [
    _DetailAction('Sign in with Google', Icons.g_mobiledata_rounded),
    _DetailAction('Account information', Icons.person_outline_rounded),
  ],
  'Sync across devices': [
    _DetailAction('Enable cloud sync', Icons.cloud_sync_outlined),
    _DetailAction('Last synchronization', Icons.history_rounded),
  ],
  'Backup status': [
    _DetailAction('Create backup', Icons.backup_outlined),
    _DetailAction('Restore backup', Icons.settings_backup_restore_rounded),
  ],
  'App blocker': [
    _DetailAction('Blocked applications', Icons.apps_rounded),
    _DetailAction('Blocked websites', Icons.language_rounded),
    _DetailAction('Blocking schedule', Icons.schedule_rounded),
  ],
  'Journal privacy': [
    _DetailAction('Enable journal lock', Icons.lock_outline_rounded),
    _DetailAction('Private entries', Icons.visibility_off_outlined),
  ],
  'Personal milestones': [
    _DetailAction('My achievements', Icons.emoji_events_outlined),
    _DetailAction('Milestone preferences', Icons.tune_rounded),
  ],
  'Habit folders': [
    _DetailAction('Morning', Icons.wb_sunny_outlined),
    _DetailAction('Afternoon', Icons.light_mode_outlined),
    _DetailAction('Evening', Icons.nightlight_outlined),
    _DetailAction('Other', Icons.folder_outlined),
  ],
  'Manage categories': [
    _DetailAction('Create category', Icons.add_circle_outline_rounded),
    _DetailAction('Edit categories', Icons.edit_outlined),
  ],
  'Reorder habits': [
    _DetailAction('Customize habit order', Icons.reorder_rounded),
  ],
  'Vacation mode': [
    _DetailAction('Enable vacation mode', Icons.beach_access_outlined),
  ],
  'Export data': [
    _DetailAction('Export habits', Icons.repeat_rounded),
    _DetailAction('Export tasks', Icons.checklist_rounded),
    _DetailAction('Export journal', Icons.menu_book_outlined),
    _DetailAction('Export everything', Icons.download_rounded),
  ],
  'Import data': [
    _DetailAction('Import backup file', Icons.upload_file_rounded),
  ],
  'Archived items': [
    _DetailAction('Archived habits', Icons.repeat_rounded),
    _DetailAction('Archived tasks', Icons.checklist_rounded),
  ],
  'App version & changelog': [
    _DetailAction('Version 1.0.0', Icons.info_outline_rounded),
    _DetailAction('View changes', Icons.history_rounded),
  ],
  'Privacy policy': [
    _DetailAction('Read privacy policy', Icons.privacy_tip_outlined),
  ],
  'Contact support': [
    _DetailAction('Contact support', Icons.email_outlined),
    _DetailAction('Report a problem', Icons.bug_report_outlined),
    _DetailAction('Send feedback', Icons.feedback_outlined),
  ],
};
