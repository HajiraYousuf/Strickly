
import 'dart:math' as math;
import 'package:flutter/material.dart';

const Color _primary = Color(0xFF72749A);
const Color _accent = Color(0xFFF58EAE);
const Color _background = Color(0xFF101116);
const Color _surface = Color(0xFF1A1B22);
const Color _surface2 = Color(0xFF22232C);
const Color _muted = Color(0xFF92939F);
const Color _green = Color(0xFF76C9A0);
const Color _blue = Color(0xFF79A9E8);
const Color _gold = Color(0xFFE4B66C);
const Color _red = Color(0xFFE78B9D);

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _period = 7;
  DateTime _month = DateTime(2026, 12);
  int _selectedDay = 17;

  void _changeMonth(int amount) {
    setState(() {
      _month = DateTime(_month.year, _month.month + amount);
      _selectedDay = 1;
    });
  }

  String get _monthName {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[_month.month - 1]} ${_month.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;

    return Scaffold(
      backgroundColor: isLight ? const Color(0xFFF6F6FA) : _background,
      appBar: AppBar(
        backgroundColor: isLight ? const Color(0xFFF6F6FA) : _background,
        elevation: 0,
        titleSpacing: 20,
        title: const Text(
          'Analytics',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: () => _showInfo(context),
            icon: const Icon(Icons.info_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        elevation: 4,
        onPressed: () => _showLogOptions(context),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            _periodSelector(),
            const SizedBox(height: 16),
            _summaryGrid(),
            const SizedBox(height: 28),

            _sectionTitle(
              'Journey & Patterns',
              Icons.explore_rounded,
              _blue,
            ),
            const SizedBox(height: 14),
            _journeyCard(),
            const SizedBox(height: 14),
            _spiralCard(),
            const SizedBox(height: 14),
            _activityTrendCard(),

            const SizedBox(height: 28),
            _sectionTitle('Mood & Emotions', Icons.favorite_rounded, _accent),
            const SizedBox(height: 14),
            _moodTrendCard(),
            const SizedBox(height: 14),
            _moodBreakdownCard(),

            const SizedBox(height: 28),
            _sectionTitle(
              'Performance',
              Icons.speed_rounded,
              _gold,
            ),
            const SizedBox(height: 14),
            _logCompositionCard(),
            const SizedBox(height: 14),
            _planningCard(),
            const SizedBox(height: 14),
            _weeklyRadarCard(),

            const SizedBox(height: 28),
            _sectionTitle(
              'Breakdowns',
              Icons.pie_chart_rounded,
              _blue,
            ),
            const SizedBox(height: 14),
            _habitMixCard(),
            const SizedBox(height: 14),
            _successDayCard(),
            const SizedBox(height: 14),
            _categoryCard(),

            const SizedBox(height: 28),
            _sectionTitle(
              'Highlights',
              Icons.emoji_events_rounded,
              _gold,
            ),
            const SizedBox(height: 14),
            _topPerformersCard(),
          ],
        ),
      ),
    );
  }

  Widget _periodSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [7, 30, 90].map((days) {
          final selected = _period == days;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _period = days),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: selected ? _primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(
                    color: selected ? Colors.white24 : Colors.transparent,
                  ),
                ),
                child: Center(
                  child: Text(
                    '${days}D',
                    style: TextStyle(
                      color: selected ? Colors.white : _muted,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _summaryGrid() {
    final items = [
      _MetricData(
        '13%',
        'Overall Success',
        Icons.pie_chart_rounded,
        _green,
        [2, 3, 2.5, 4, 3.2, 4.5, 4],
        '↑',
      ),
      _MetricData(
        '0.5h',
        'Focus',
        Icons.timer_rounded,
        _accent,
        [1, 2, 3, 2.4, 2, 2.7, 2],
        '↑',
      ),
      _MetricData(
        '0',
        'Best Streak',
        Icons.local_fire_department_rounded,
        _gold,
        [1, 1.4, 2, 1.6, 1.4, 1.8, 1.5],
        '',
      ),
      _MetricData(
        '2',
        'Success Points',
        Icons.military_tech_rounded,
        _blue,
        [1, 2, 1.5, 3, 2.5, 3.5, 3],
        '↑',
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.36,
      ),
      itemBuilder: (context, index) => _metricCard(items[index]),
    );
  }

  Widget _metricCard(_MetricData data) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: data.color.withOpacity(.13),
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: data.color.withOpacity(.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: data.color.withOpacity(.2),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(data.icon, color: data.color, size: 18),
              ),
              const Spacer(),
              if (data.change.isNotEmpty)
                Text(
                  data.change,
                  style: const TextStyle(
                    color: _green,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                data.value,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 55,
                height: 30,
                child: CustomPaint(
                  painter: _LinePainter(
                    values: data.values,
                    color: data.color,
                    showDots: false,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            data.title,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: List.generate(
              5,
              (i) => Expanded(
                child: Container(
                  height: 3,
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(
                    color: data.color.withOpacity(i == 0 ? .9 : .25),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 21),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _card({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(16),
  }) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(.055)),
      ),
      child: child,
    );
  }

  Widget _cardHeading(
    String title,
    IconData icon, {
    Color color = _primary,
    Widget? trailing,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(.16),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  Widget _insight(String text, {IconData icon = Icons.lightbulb_outline}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _primary.withOpacity(.12),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _gold, size: 18),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11,
                height: 1.5,
                color: Colors.white70,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _journeyCard() {
    final firstWeekday = DateTime(_month.year, _month.month, 1).weekday;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final activeDays = [13, 15, 16, 17];

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeading(
            'Overall Journey',
            Icons.calendar_month_rounded,
            color: _blue,
          ),
          const SizedBox(height: 17),
          Row(
            children: [
              IconButton(
                onPressed: () => _changeMonth(-1),
                icon: const Icon(Icons.chevron_left_rounded, color: _muted),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    _monthName,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _changeMonth(1),
                icon: const Icon(Icons.chevron_right_rounded, color: _muted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                .map((day) => Expanded(
                      child: Center(
                        child: Text(
                          day,
                          style: const TextStyle(
                            color: _muted,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: ((firstWeekday - 1) + daysInMonth),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 7,
              crossAxisSpacing: 4,
            ),
            itemBuilder: (context, index) {
              final day = index - firstWeekday + 2;
              if (day < 1 || day > daysInMonth) {
                return const SizedBox();
              }

              final active = activeDays.contains(day);
              final selected = day == _selectedDay;

              return GestureDetector(
                onTap: () => setState(() => _selectedDay = day),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected
                        ? _blue.withOpacity(.24)
                        : Colors.transparent,
                    border: Border.all(
                      color: active
                          ? _green
                          : selected
                              ? _blue
                              : Colors.transparent,
                      width: active || selected ? 1.5 : 0,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '$day',
                      style: TextStyle(
                        color: active || selected ? Colors.white : _muted,
                        fontWeight:
                            active || selected ? FontWeight.w800 : null,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          _insight(
            "Every streak starts with Day 1. Pick your easiest habit today and let's get that progress ring moving!",
            icon: Icons.trending_up_rounded,
          ),
        ],
      ),
    );
  }

  Widget _spiralCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeading('Habit Spiral', Icons.track_changes_rounded,
              color: _primary),
          const SizedBox(height: 12),
          const Center(
            child: Text('Today',
                style: TextStyle(color: _muted, fontSize: 11)),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 145,
            child: CustomPaint(
              painter: _SpiralPainter(),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const CircleAvatar(radius: 4, backgroundColor: _muted),
              const SizedBox(width: 6),
              const Text('7d ago — Low Activity',
                  style: TextStyle(color: _muted, fontSize: 10)),
              const Spacer(),
              const CircleAvatar(radius: 4, backgroundColor: _blue),
              const SizedBox(width: 6),
              const Text('High Activity',
                  style: TextStyle(color: _muted, fontSize: 10)),
            ],
          ),
          _insight(
            'The spiral looks a bit thin lately. Try anchoring your habits to a specific time to fill the gaps.',
          ),
        ],
      ),
    );
  }

  Widget _activityTrendCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeading('Activity Trend', Icons.show_chart_rounded,
              color: _blue),
          const SizedBox(height: 22),
          SizedBox(
            height: 145,
            child: CustomPaint(
              painter: _ChartPainter(
                values: const [0, 1, 3, 0, 0, 0, 0],
                color: _blue,
                maxValue: 4,
              ),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 8),
          _axisLabels(['Dec 11', 'Dec 12', 'Dec 13', 'Dec 14',
            'Dec 15', 'Dec 16', 'Dec 17']),
          _insight(
            'Activity is dipping slightly. Remember: even a 1-minute version of your habit is a win.',
          ),
        ],
      ),
    );
  }

  Widget _axisLabels(List<String> labels) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: labels
          .map((e) => Text(
                e,
                style: const TextStyle(color: _muted, fontSize: 8),
              ))
          .toList(),
    );
  }

  Widget _moodTrendCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeading('Mood Trend', Icons.auto_awesome_rounded,
              color: _accent),
          const SizedBox(height: 18),
          ...[
            ['Peak', .95],
            ['Good', .75],
            ['Stable', .55],
            ['Low', .35],
            ['Tough', .15],
          ].map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  SizedBox(
                    width: 55,
                    child: Text(
                      item[0] as String,
                      style: const TextStyle(color: _muted, fontSize: 11),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      height: 1,
                      color: Colors.white.withOpacity(.10),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 3),
          _insight('Latest Mood Insight — Log your mood to see insights!',
              icon: Icons.auto_awesome_rounded),
        ],
      ),
    );
  }

  Widget _moodBreakdownCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeading('Mood Breakdown', Icons.sentiment_satisfied_alt_rounded,
              color: _blue),
          const SizedBox(height: 20),
          const Center(
            child: Column(
              children: [
                Text('😐', style: TextStyle(fontSize: 43)),
                SizedBox(height: 10),
                Text(
                  'No mood data yet',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 5),
                Text(
                  'Log your moods to see the breakdown.',
                  style: TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
        ],
      ),
    );
  }

  Widget _logCompositionCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeading('Log Composition', Icons.view_list_rounded,
              color: _blue),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: const LinearProgressIndicator(
              value: 1,
              minHeight: 12,
              backgroundColor: _surface2,
              valueColor: AlwaysStoppedAnimation(_blue),
            ),
          ),
          const SizedBox(height: 17),
          _legendRow(_blue, 'Success', '100%'),
          _legendRow(_accent, 'Streak Freezes', '0%'),
          _legendRow(_red, 'Low Activity', '0%'),
          _insight(
            'Excellent balance! You are effectively hitting your goals while maintaining high resilience.',
          ),
        ],
      ),
    );
  }

  Widget _legendRow(Color color, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          CircleAvatar(radius: 4, backgroundColor: color),
          const SizedBox(width: 9),
          Expanded(
            child: Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ),
          Text(value,
              style: const TextStyle(
                  fontSize: 11, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _planningCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeading('Planning vs Execution', Icons.track_changes_rounded,
              color: _blue),
          const SizedBox(height: 15),
          Row(
            children: [
              _smallLegend(_blue, 'Planned'),
              const SizedBox(width: 18),
              _smallLegend(_green, 'Completed'),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 155,
            child: CustomPaint(
              painter: _MultiLinePainter(
                first: const [1.5, 2.5, 5, 5, 5, 5, 5],
                second: const [0, 0, 1.7, 0, 0, 0, 0],
              ),
              child: const SizedBox.expand(),
            ),
          ),
          _axisLabels(['Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Today']),
          _insight(
            'Today: 0/5 — Execution at 0%. Try smaller, more achievable goals.',
            icon: Icons.trending_down_rounded,
          ),
        ],
      ),
    );
  }

  Widget _smallLegend(Color color, String label) {
    return Row(
      children: [
        CircleAvatar(radius: 4, backgroundColor: color),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: _muted, fontSize: 10)),
      ],
    );
  }

  Widget _weeklyRadarCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeading('Weekly Radar Progress', Icons.radar_rounded,
              color: _blue),
          const SizedBox(height: 15),
          SizedBox(
            height: 220,
            child: CustomPaint(
              painter: _RadarPainter(),
              child: const SizedBox.expand(),
            ),
          ),
          _insight(
            'Fri seems to be a hurdle. Plan something extra small for that day to keep the chain alive.',
          ),
        ],
      ),
    );
  }

  Widget _habitMixCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeading('Habit Mix', Icons.donut_large_rounded,
              color: _blue),
          const SizedBox(height: 20),
          Row(
            children: [
              SizedBox(
                width: 145,
                height: 145,
                child: CustomPaint(
                  painter: _DonutPainter(),
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('3',
                            style: TextStyle(
                                fontSize: 25, fontWeight: FontWeight.w900)),
                        Text('Habits',
                            style: TextStyle(color: _muted, fontSize: 10)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  children: [
                    _legendRow(_green, 'Basic', '0 Habits'),
                    _legendRow(_blue, 'Counter', '2 Habits'),
                    _legendRow(_red, 'Focus', '1 Habits'),
                    _legendRow(_accent, 'Quit Habits', '0 Habits'),
                  ],
                ),
              ),
            ],
          ),
          _insight(
            'Including Focus sessions suggests you value deep work alongside habit formation. Excellent mix.',
          ),
        ],
      ),
    );
  }

  Widget _successDayCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeading('Success Day', Icons.bar_chart_rounded,
              color: _gold),
          const SizedBox(height: 20),
          SizedBox(
            height: 145,
            child: CustomPaint(
              painter: _BarChartPainter(
                values: const [0.7, 0, 0, 3, 0, 0, 0],
              ),
              child: const SizedBox.expand(),
            ),
          ),
          const SizedBox(height: 8),
          _axisLabels(['M', 'T', 'W', 'T', 'F', 'S', 'S']),
          _insight(
            "Sun is your power day! You're most productive then—use it for your most challenging tasks.",
            icon: Icons.bolt_rounded,
          ),
        ],
      ),
    );
  }

  Widget _categoryCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeading('Category Completion', Icons.grid_view_rounded,
              color: _blue),
          const SizedBox(height: 20),
          _categoryProgress('Study', 3, .85, _blue),
          const SizedBox(height: 18),
          _categoryProgress('Health', 1, .35, _green),
          _insight(
            "You're a master of 'study'. Let that success motivate you to push further in other areas.",
            icon: Icons.military_tech_rounded,
          ),
        ],
      ),
    );
  }

  Widget _categoryProgress(
      String name, int success, double progress, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(name,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            Text('$success success',
                style: const TextStyle(color: _muted, fontSize: 11)),
          ],
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 7,
            backgroundColor: _surface2,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }

  Widget _topPerformersCard() {
    final performers = [
      ['study', '2 success points', Icons.timer_rounded, _blue],
      ['Drink Water', '1 success point', Icons.water_drop_rounded, _blue],
      ['chia seed with water', '1 success point',
        Icons.local_fire_department_rounded, _gold],
    ];

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeading('Top Performers', Icons.star_rounded,
              color: _gold),
          const SizedBox(height: 17),
          ...performers.map((item) {
            final color = item[3] as Color;
            return Padding(
              padding: const EdgeInsets.only(bottom: 17),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: color.withOpacity(.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(item[2] as IconData, color: color, size: 19),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item[0] as String,
                            style: const TextStyle(
                                fontWeight: FontWeight.w800, fontSize: 12)),
                        const SizedBox(height: 3),
                        Text(item[1] as String,
                            style: const TextStyle(
                                color: _muted, fontSize: 10)),
                      ],
                    ),
                  ),
                  const SizedBox(
                    width: 55,
                    height: 25,
                    child: CustomPaint(
                      painter: _LinePainter(
                        values: [1, 1.5, 1.3, 2, 2.4],
                        color: _green,
                        showDots: false,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          _insight(
            "'study' is your current Keystone Habit. Its success likely spills over into your other goals.",
            icon: Icons.star_rounded,
          ),
        ],
      ),
    );
  }

  void _showLogOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            const Text('Quick Log',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            _logOption(
              context,
              Icons.sentiment_satisfied_alt_rounded,
              'Log Mood',
              'Record how you feel today',
            ),
            _logOption(
              context,
              Icons.check_circle_outline_rounded,
              'Log Habit',
              'Record a completed habit',
            ),
            _logOption(
              context,
              Icons.timer_outlined,
              'Log Focus Session',
              'Record your focus time',
            ),
          ],
        ),
      ),
    );
  }

  Widget _logOption(
      BuildContext context, IconData icon, String title, String subtitle) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: _primary.withOpacity(.2),
        child: Icon(icon, color: _accent),
      ),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle,
          style: const TextStyle(color: _muted, fontSize: 11)),
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$title will be connected next.')),
        );
      },
    );
  }

  void _showInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _surface,
        title: const Text('Your Analytics'),
        content: const Text(
          'Track your habits, activity, mood and progress over time. '
          'Your analytics will become more accurate as you log activities.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }
}

class _MetricData {
  final String value;
  final String title;
  final IconData icon;
  final Color color;
  final List<double> values;
  final String change;

  const _MetricData(
    this.value,
    this.title,
    this.icon,
    this.color,
    this.values,
    this.change,
  );
}

class _LinePainter extends CustomPainter {
  final List<double> values;
  final Color color;
  final bool showDots;

  const _LinePainter({
    required this.values,
    required this.color,
    this.showDots = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final maxValue = values.reduce(math.max);
    final minValue = values.reduce(math.min);
    final range = (maxValue - minValue).abs() < .01 ? 1.0 : maxValue - minValue;

    final points = List.generate(values.length, (i) {
      return Offset(
        i * size.width / (values.length - 1),
        size.height - ((values[i] - minValue) / range) * size.height,
      );
    });

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    if (showDots) {
      for (final point in points) {
        canvas.drawCircle(point, 2.5, Paint()..color = color);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _LinePainter oldDelegate) => true;
}

class _ChartPainter extends CustomPainter {
  final List<double> values;
  final Color color;
  final double maxValue;

  const _ChartPainter({
    required this.values,
    required this.color,
    this.maxValue = 5,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final chartHeight = size.height - 15;
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(.08)
      ..strokeWidth = 1;

    for (int i = 0; i < 4; i++) {
      final y = chartHeight * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final points = List.generate(values.length, (i) {
      return Offset(
        i * size.width / (values.length - 1),
        chartHeight - (values[i] / maxValue) * chartHeight,
      );
    });

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    final fill = Path.from(path)
      ..lineTo(size.width, chartHeight)
      ..lineTo(0, chartHeight)
      ..close();

    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          colors: [color.withOpacity(.25), color.withOpacity(0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round,
    );

    for (final point in points) {
      canvas.drawCircle(point, 3, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) => true;
}

class _MultiLinePainter extends CustomPainter {
  final List<double> first;
  final List<double> second;

  const _MultiLinePainter({
    required this.first,
    required this.second,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < 4; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()..color = Colors.white.withOpacity(.08),
      );
    }

    _drawLine(canvas, size, first, _blue);
    _drawLine(canvas, size, second, _green);
  }

  void _drawLine(Canvas canvas, Size size, List<double> values, Color color) {
    final points = List.generate(values.length, (i) {
      return Offset(
        i * size.width / (values.length - 1),
        size.height - (values[i] / 6) * size.height,
      );
    });

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    for (final point in points) {
      canvas.drawCircle(point, 3, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _MultiLinePainter oldDelegate) => true;
}

class _BarChartPainter extends CustomPainter {
  final List<double> values;

  const _BarChartPainter({required this.values});

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width / (values.length * 1.7);
    for (int i = 0; i < values.length; i++) {
      final height = (values[i] / 3.5) * (size.height - 10);
      final x = i * size.width / values.length +
          (size.width / values.length - width) / 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, size.height - height, width, height),
        const Radius.circular(6),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = values[i] > 0 ? _blue : _surface2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) => true;
}

class _DonutPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: 57);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 17
      ..strokeCap = StrokeCap.round;

    const sections = [
      [0.67, _blue],
      [0.33, _red],
    ];

    double start = -math.pi / 2;
    for (final section in sections) {
      final sweep = (section[0] as double) * math.pi * 2;
      paint.color = section[1] as Color;
      canvas.drawArc(rect, start, sweep - .06, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => false;
}

class _RadarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * .34;
    const count = 7;

    Offset point(int i, double scale) {
      final angle = -math.pi / 2 + (2 * math.pi * i / count);
      return Offset(
        center.dx + math.cos(angle) * radius * scale,
        center.dy + math.sin(angle) * radius * scale,
      );
    }

    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int level = 1; level <= 4; level++) {
      final path = Path();
      for (int i = 0; i < count; i++) {
        final p = point(i, level / 4);
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    for (int i = 0; i < count; i++) {
      final p = point(i, 1);
      canvas.drawLine(center, p, gridPaint);
    }

    const values = [.15, .2, .9, .2, .15, .15, .2];
    final area = Path();
    for (int i = 0; i < count; i++) {
      final p = point(i, values[i]);
      if (i == 0) {
        area.moveTo(p.dx, p.dy);
      } else {
        area.lineTo(p.dx, p.dy);
      }
    }
    area.close();

    canvas.drawPath(
      area,
      Paint()
        ..color = _blue.withOpacity(.25)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      area,
      Paint()
        ..color = _blue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    const labels = ['Fri', 'Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu'];
    for (int i = 0; i < count; i++) {
      final p = point(i, 1.25);
      final text = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: const TextStyle(color: _muted, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, p - Offset(text.width / 2, text.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) => false;
}

class _SpiralPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final path = Path();

    for (double t = 0; t < math.pi * 5; t += .08) {
      final radius = 3 + t * 3.1;
      final point = Offset(
        center.dx + math.cos(t) * radius,
        center.dy + math.sin(t) * radius,
      );
      if (t == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }

    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          colors: [_muted, _blue, _green],
        ).createShader(Offset.zero & size)
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(
      center,
      5,
      Paint()..color = _blue,
    );
  }

  @override
  bool shouldRepaint(covariant _SpiralPainter oldDelegate) => false;
}
