
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class JournalEntry {
  final String id;
  String title;
  String content;
  DateTime date;
  String mood;
  Color color;
  bool pinned;
  String? label;

  JournalEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    required this.mood,
    required this.color,
    this.pinned = false,
    this.label,
  });
}

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  bool timelineView = false;
  String selectedMood = '';
  String selectedLabel = 'All';
  final List<String> labels = ['Morning Kickstart', 'Personal', 'Study'];
  final List<JournalEntry> entries = [
    JournalEntry(
      id: '1',
      title: 'Morning Kickstart',
      content: 'Routine completed via execution mode.',
      date: DateTime(2026, 12, 17, 14, 21),
      mood: '😊',
      color: const Color(0xFFF18B9C),
      label: 'Morning Kickstart',
    ),
    JournalEntry(
      id: '2',
      title: 'New Note - Dec 15, 2026',
      content: 'I am so tired.',
      date: DateTime(2026, 12, 15, 20, 53),
      mood: '📝',
      color: const Color(0xFF7776B8),
      label: 'Personal',
    ),
    JournalEntry(
      id: '3',
      title: 'Morning Kickstart',
      content: 'Routine completed via execution mode.',
      date: DateTime(2026, 12, 15, 14, 38),
      mood: '😊',
      color: const Color(0xFFE9A06F),
      label: 'Morning Kickstart',
    ),
  ];

  Color get surface => Theme.of(context).cardColor;
  Color get textColor => Theme.of(context).colorScheme.onSurface;
  Color get muted => textColor.withValues(alpha: .55);

  List<JournalEntry> get filteredEntries {
    return entries.where((entry) {
      final labelMatch = selectedLabel == 'All' ||
          entry.label == selectedLabel;
      final moodMatch = selectedMood.isEmpty ||
          entry.mood == selectedMood;
      return labelMatch && moodMatch;
    }).toList()
      ..sort((a, b) {
        if (a.pinned != b.pinned) {
          return a.pinned ? -1 : 1;
        }
        return b.date.compareTo(a.date);
      });
  }

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<JournalEntry>>{};
    for (final entry in filteredEntries) {
      final key = _dateGroup(entry.date);
      grouped.putIfAbsent(key, () => []).add(entry);
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Journal',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: 'Labels',
            onPressed: _showLabels,
            icon: const Icon(Icons.sell_outlined),
          ),
          IconButton(
            tooltip: 'Filter',
            onPressed: _showFilters,
            icon: const Icon(Icons.filter_list_rounded),
          ),
          IconButton(
            tooltip: 'New entry',
            onPressed: _newEntry,
            icon: const Icon(Icons.add_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          _viewSwitcher(),
          _activeFilters(),
          Expanded(
            child: filteredEntries.isEmpty
                ? _emptyState()
                : timelineView
                    ? _timelineView()
                    : _gridView(grouped),
          ),
        ],
      ),
    );
  }

  Widget _viewSwitcher() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          _switchItem('Journal', false),
          _switchItem('Timeline', true),
        ],
      ),
    );
  }

  Widget _switchItem(String title, bool isTimeline) {
    final active = timelineView == isTimeline;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => timelineView = isTimeline),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: active ? surface : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: active ? textColor : muted,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _activeFilters() {
    if (selectedLabel == 'All' && selectedMood.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Row(
        children: [
          if (selectedLabel != 'All')
            _filterChip(selectedLabel, () {
              setState(() => selectedLabel = 'All');
            }),
          if (selectedMood.isNotEmpty)
            _filterChip(selectedMood, () {
              setState(() => selectedMood = '');
            }),
          TextButton(
            onPressed: () => setState(() {
              selectedLabel = 'All';
              selectedMood = '';
            }),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String text, VoidCallback onRemove) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InputChip(
        label: Text(text),
        onDeleted: onRemove,
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  Widget _gridView(Map<String, List<JournalEntry>> grouped) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: grouped.entries.map((group) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 12),
              child: Text(
                group.key,
                style: TextStyle(
                  color: textColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: group.value.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: 190,
              ),
              itemBuilder: (context, index) {
                final entry = group.value[index];
                return _journalCard(entry);
              },
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _journalCard(JournalEntry entry) {
    return GestureDetector(
      onTap: () => _openEntry(entry),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              entry.color,
              Color.lerp(entry.color, const Color(0xFFFFC6A5), .45)!,
            ],
          ),
          borderRadius: BorderRadius.circular(19),
          boxShadow: [
            BoxShadow(
              color: entry.color.withValues(alpha: .18),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert,
                  color: Colors.white,
                ),
                padding: EdgeInsets.zero,
                onSelected: (value) {
                  if (value == 'edit') _editEntry(entry);
                  if (value == 'pin') {
                    setState(() => entry.pinned = !entry.pinned);
                  }
                  if (value == 'delete') _deleteEntry(entry);
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit'),
                  ),
                  PopupMenuItem(
                    value: 'pin',
                    child: Text(entry.pinned ? 'Unpin' : 'Pin'),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete'),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Text(entry.mood, style: const TextStyle(fontSize: 19)),
                const SizedBox(width: 7),
                Text(
                  DateFormat('MMM d').format(entry.date),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (entry.pinned) ...[
                  const Spacer(),
                  const Icon(Icons.push_pin, size: 14, color: Colors.white),
                ],
              ],
            ),
            const SizedBox(height: 9),
            Text(
              entry.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              entry.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timelineView() {
    final list = filteredEntries;
    final dates = <String, List<JournalEntry>>{};
    for (final entry in list) {
      final key = DateFormat('dd MMM').format(entry.date).toUpperCase();
      dates.putIfAbsent(key, () => []).add(entry);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: dates.entries.map((group) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 65,
              child: Padding(
                padding: const EdgeInsets.only(top: 17),
                child: Text(
                  group.key,
                  style: TextStyle(
                    color: muted,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Column(
                children: group.value.map((entry) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          children: [
                            Container(
                              width: 9,
                              height: 9,
                              margin: const EdgeInsets.only(top: 18),
                              decoration: const BoxDecoration(
                                color: Color(0xFF72749A),
                                shape: BoxShape.circle,
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 95,
                              color: muted.withValues(alpha: .25),
                            ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => _openEntry(entry),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: surface,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: muted.withValues(alpha: .12),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        entry.mood,
                                        style: const TextStyle(fontSize: 19),
                                      ),
                                      const SizedBox(width: 9),
                                      Expanded(
                                        child: Text(
                                          entry.title,
                                          style: TextStyle(
                                            color: textColor,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        DateFormat('HH:mm').format(entry.date),
                                        style: TextStyle(
                                          color: muted,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 9),
                                  Text(
                                    entry.content,
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_stories_outlined, size: 52, color: muted),
          const SizedBox(height: 12),
          Text(
            'No journal entries yet',
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Capture your thoughts and moments.',
            style: TextStyle(color: muted, fontSize: 12),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _newEntry,
            icon: const Icon(Icons.add),
            label: const Text('Create entry'),
          ),
        ],
      ),
    );
  }

  String _dateGroup(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final value = DateTime(date.year, date.month, date.day);

    if (value == today) return 'Today';
    if (value == yesterday) return 'Yesterday';
    return DateFormat('EEEE, MMM d, yyyy').format(date);
  }

  void _showLabels() {
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
                MediaQuery.of(context).viewInsets.bottom + 24,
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
                        color: muted.withValues(alpha: .4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Labels',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: 'Create new label',
                      prefixIcon: const Icon(Icons.add),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.check),
                        onPressed: () {
                          final value = controller.text.trim();
                          if (value.isNotEmpty && !labels.contains(value)) {
                            setState(() => labels.add(value));
                            setSheetState(() {});
                            controller.clear();
                          }
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onSubmitted: (value) {
                      final name = value.trim();
                      if (name.isNotEmpty && !labels.contains(name)) {
                        setState(() => labels.add(name));
                        setSheetState(() {});
                        controller.clear();
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: labels.map((label) {
                      return InputChip(
                        label: Text(label),
                        onPressed: () {
                          setState(() => selectedLabel = label);
                          Navigator.pop(sheetContext);
                        },
                        onDeleted: () {
                          setState(() {
                            labels.remove(label);
                            if (selectedLabel == label) {
                              selectedLabel = 'All';
                            }
                          });
                          setSheetState(() {});
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showFilters() {
    String tempLabel = selectedLabel;
    String tempMood = selectedMood;

    showModalBottomSheet(
      context: context,
      backgroundColor: surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filter entries',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text('Label'),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: tempLabel,
                    items: ['All', ...labels].map((label) {
                      return DropdownMenuItem(
                        value: label,
                        child: Text(label),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setSheetState(() => tempLabel = value ?? 'All');
                    },
                  ),
                  const SizedBox(height: 18),
                  const Text('Mood'),
                  const SizedBox(height: 10),
                  _moodPicker(
                    tempMood,
                    (value) => setSheetState(() => tempMood = value),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        setState(() {
                          selectedLabel = tempLabel;
                          selectedMood = tempMood;
                        });
                        Navigator.pop(sheetContext);
                      },
                      child: const Text('Apply filters'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _moodPicker(String selected, ValueChanged<String> onSelect) {
    const moods = ['😊', '😌', '😔', '😢', '😡', '😍', '😴'];
    return Wrap(
      spacing: 10,
      children: moods.map((mood) {
        final active = selected == mood;
        return ChoiceChip(
          label: Text(mood, style: const TextStyle(fontSize: 20)),
          selected: active,
          onSelected: (_) => onSelect(active ? '' : mood),
        );
      }).toList(),
    );
  }

  void _newEntry() {
    _entryEditor();
  }

  void _editEntry(JournalEntry entry) {
    _entryEditor(entry: entry);
  }

  void _entryEditor({JournalEntry? entry}) {
    final titleController = TextEditingController(text: entry?.title ?? '');
    final contentController =
        TextEditingController(text: entry?.content ?? '');
    String mood = entry?.mood ?? '😊';
    String label = entry?.label ?? '';
    final isEditing = entry != null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: surface,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                14,
                20,
                MediaQuery.of(context).viewInsets.bottom + 12,
              ),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * .83,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: const Icon(Icons.close),
                        ),
                        Expanded(
                          child: Text(
                            isEditing ? 'Edit Entry' : 'New Entry',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            if (contentController.text.trim().isEmpty) {
                              return;
                            }
                            setState(() {
                              if (entry == null) {
                                entries.add(
                                  JournalEntry(
                                    id: DateTime.now()
                                        .microsecondsSinceEpoch
                                        .toString(),
                                    title: titleController.text.trim().isEmpty
                                        ? 'New Note'
                                        : titleController.text.trim(),
                                    content: contentController.text.trim(),
                                    date: DateTime.now(),
                                    mood: mood,
                                    color: const Color(0xFF7776B8),
                                    label: label.isEmpty ? null : label,
                                  ),
                                );
                              } else {
                                entry.title = titleController.text.trim();
                                entry.content =
                                    contentController.text.trim();
                                entry.mood = mood;
                                entry.label = label.isEmpty ? null : label;
                              }
                            });
                            Navigator.pop(sheetContext);
                          },
                          child: const Text(
                            'Save',
                            style: TextStyle(
                              color: Color(0xFF72749A),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                        hintText: 'Entry Title',
                        filled: true,
                        fillColor: Theme.of(context)
                            .colorScheme
                            .surfaceContainerHighest,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _moodPicker(
                      mood,
                      (value) => setSheetState(() => mood = value),
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      value: label.isEmpty ? null : label,
                      hint: const Text('Add a label'),
                      items: labels.map((item) {
                        return DropdownMenuItem(
                          value: item,
                          child: Text(item),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setSheetState(() => label = value ?? '');
                      },
                    ),
                    const SizedBox(height: 18),
                    Expanded(
                      child: TextField(
                        controller: contentController,
                        maxLines: null,
                        expands: true,
                        textAlignVertical: TextAlignVertical.top,
                        decoration: const InputDecoration(
                          hintText: "What's on your mind?",
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                    _formattingToolbar(),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _formattingToolbar() {
    final tools = ['H1', 'H2', 'T', 'B', 'I', 'U', 'S'];
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: muted.withValues(alpha: .18)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          ...tools.map((tool) {
            return Text(
              tool,
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w800,
                decoration: tool == 'U'
                    ? TextDecoration.underline
                    : tool == 'S'
                        ? TextDecoration.lineThrough
                        : null,
              ),
            );
          }),
          Icon(Icons.highlight_outlined, color: textColor),
          Icon(Icons.image_outlined, color: muted),
        ],
      ),
    );
  }

  void _openEntry(JournalEntry entry) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => JournalEntryDetailScreen(
          entry: entry,
          labels: labels,
          onChanged: () => setState(() {}),
          onDelete: () {
            setState(() => entries.removeWhere((e) => e.id == entry.id));
          },
        ),
      ),
    );
  }

  void _deleteEntry(JournalEntry entry) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete entry?'),
        content: const Text('This journal entry will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() => entries.removeWhere((e) => e.id == entry.id));
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class JournalEntryDetailScreen extends StatefulWidget {
  final JournalEntry entry;
  final List<String> labels;
  final VoidCallback onChanged;
  final VoidCallback onDelete;

  const JournalEntryDetailScreen({
    super.key,
    required this.entry,
    required this.labels,
    required this.onChanged,
    required this.onDelete,
  });

  @override
  State<JournalEntryDetailScreen> createState() =>
      _JournalEntryDetailScreenState();
}

class _JournalEntryDetailScreenState
    extends State<JournalEntryDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final muted = textColor.withValues(alpha: .55);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Entry'),
        actions: [
          TextButton(
            onPressed: _edit,
            child: const Text(
              'Edit',
              style: TextStyle(
                color: Color(0xFF72749A),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              setState(() => entry.pinned = !entry.pinned);
              widget.onChanged();
            },
            icon: Icon(
              entry.pinned ? Icons.push_pin : Icons.push_pin_outlined,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            height: 165,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  entry.color,
                  Color.lerp(entry.color, const Color(0xFFFFC6A5), .5)!,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Center(
              child: Icon(
                Icons.description_outlined,
                color: Colors.white,
                size: 48,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Text(entry.mood, style: const TextStyle(fontSize: 25)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  entry.title,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${DateFormat('MMMM d, yyyy').format(entry.date)} · ${DateFormat('HH:mm').format(entry.date)}',
            style: TextStyle(color: muted, fontSize: 12),
          ),
          if (entry.label != null) ...[
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                label: Text(entry.label!),
                avatar: const Icon(Icons.sell_outlined, size: 15),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text(
            entry.content,
            style: TextStyle(
              color: textColor,
              fontSize: 15,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: _edit,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit entry'),
          ),
        ],
      ),
    );
  }

  void _edit() {
    final title = TextEditingController(text: widget.entry.title);
    final content = TextEditingController(text: widget.entry.content);
    String mood = widget.entry.mood;
    String label = widget.entry.label ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Edit Entry',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: title,
                      decoration: const InputDecoration(
                        labelText: 'Entry Title',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: ['😊', '😌', '😔', '😢', '😡', '😍', '😴']
                          .map((item) => ChoiceChip(
                                label: Text(
                                  item,
                                  style: const TextStyle(fontSize: 19),
                                ),
                                selected: mood == item,
                                onSelected: (_) =>
                                    setSheetState(() => mood = item),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: label.isEmpty ? null : label,
                      hint: const Text('Label'),
                      items: widget.labels.map((item) {
                        return DropdownMenuItem(
                          value: item,
                          child: Text(item),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setSheetState(() => label = value ?? '');
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: content,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        hintText: "What's on your mind?",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          setState(() {
                            widget.entry.title = title.text.trim();
                            widget.entry.content = content.text.trim();
                            widget.entry.mood = mood;
                            widget.entry.label =
                                label.isEmpty ? null : label;
                          });
                          widget.onChanged();
                          Navigator.pop(sheetContext);
                        },
                        child: const Text('Save changes'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
