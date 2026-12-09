import 'package:flutter/material.dart';
import '../models/subject.dart';
import '../models/task.dart';
import '../widgets/priority_badge.dart';
import 'task_details_screen.dart';

class CalendarScreen extends StatefulWidget {
  final List<AcademicTask> tasks;
  final List<Subject> subjects;
  final void Function(AcademicTask updatedTask)? onTaskUpdated;

  const CalendarScreen({
    super.key,
    required this.tasks,
    this.subjects = const [],
    this.onTaskUpdated,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _focusedMonth;
  late DateTime _selectedDate;

  static const List<String> _monthNames = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _shortMonthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _weekDays = [
    'S',
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month, 1);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  List<AcademicTask> _tasksForDay(DateTime day) {
    return widget.tasks.where((t) => _isSameDay(t.deadline, day)).toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
  }

  void _changeMonth(int offset) {
    setState(() {
      _focusedMonth = DateTime(
        _focusedMonth.year,
        _focusedMonth.month + offset,
        1,
      );
    });
  }

  void _jumpToToday() {
    final now = DateTime.now();
    setState(() {
      _focusedMonth = DateTime(now.year, now.month, 1);
      _selectedDate = DateTime(now.year, now.month, now.day);
    });
  }

  Future<void> _openTaskDetails(AcademicTask task) async {
    final availableSubjects = widget.subjects.isNotEmpty
        ? widget.subjects
        : widget.tasks.map((t) => t.subject).toSet().toList();

    final updated = await Navigator.push<AcademicTask>(
      context,
      MaterialPageRoute(
        builder: (_) => TaskDetailsScreen(
          task: task,
          subjects: availableSubjects,
        ),
      ),
    );

    if (updated != null) {
      setState(() {
        final idx = widget.tasks.indexWhere((t) => t.id == updated.id);
        if (idx != -1) {
          widget.tasks[idx] = updated;
        }
      });
      widget.onTaskUpdated?.call(updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final today = DateTime.now();

    final daysInMonth = DateTime(
      _focusedMonth.year,
      _focusedMonth.month + 1,
      0,
    ).day;

    final firstWeekdayOffset = _focusedMonth.weekday % 7;
    final totalCells = firstWeekdayOffset + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    final selectedTasks = _tasksForDay(_selectedDate);
    final selectedShortLabel =
        '${_shortMonthNames[_selectedDate.month - 1]} ${_selectedDate.day}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Academic Calendar'),
        actions: [
          IconButton(
            onPressed: _jumpToToday,
            tooltip: 'Jump to Today',
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                border: Border.all(color: colorScheme.primary, width: 1.5),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${today.day}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
            children: [
              // Month Header (Google Calendar style)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () => _changeMonth(-1),
                    icon: const Icon(Icons.chevron_left_rounded),
                    tooltip: 'Previous Month',
                  ),
                  Text(
                    '${_monthNames[_focusedMonth.month - 1].toUpperCase()} ${_focusedMonth.year}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                    ),
                  ),
                  IconButton(
                    onPressed: () => _changeMonth(1),
                    icon: const Icon(Icons.chevron_right_rounded),
                    tooltip: 'Next Month',
                  ),
                ],
              ),
              const SizedBox(height: 6),

              // Weekday Letters (S M T W T F S)
              Row(
                children: List.generate(7, (i) {
                  final isSunday = i == 0;
                  return Expanded(
                    child: Center(
                      child: Text(
                        _weekDays[i],
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isSunday
                              ? Colors.redAccent
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),

              // Compact Calendar Grid (Zero Overflow on Desktop & Mobile)
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: rowCount * 7,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 4,
                  mainAxisExtent: 58,
                ),
                itemBuilder: (context, index) {
                  final dayNumber = index - firstWeekdayOffset + 1;
                  if (dayNumber < 1 || dayNumber > daysInMonth) {
                    return const SizedBox.shrink();
                  }

                  final cellDate = DateTime(
                    _focusedMonth.year,
                    _focusedMonth.month,
                    dayNumber,
                  );
                  final dayTasks = _tasksForDay(cellDate);
                  final isSelected = _isSameDay(cellDate, _selectedDate);
                  final isToday = _isSameDay(cellDate, today);
                  final isSunday = cellDate.weekday == DateTime.sunday;
                  final hasTasks = dayTasks.isNotEmpty;

                  final primaryTaskColor = hasTasks
                      ? Color(dayTasks.first.subject.colorValue)
                      : colorScheme.primary;

                  return InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      setState(() {
                        _selectedDate = cellDate;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 3,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? colorScheme.primary.withValues(alpha: 0.12)
                            : hasTasks
                                ? primaryTaskColor.withValues(alpha: 0.08)
                                : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: isSelected
                            ? Border.all(
                                color: colorScheme.outline,
                                width: 1.4,
                              )
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          // Date Number Pill (White/Primary badge if Today)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isToday
                                  ? colorScheme.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$dayNumber',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isToday || isSelected || hasTasks
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: isToday
                                    ? colorScheme.onPrimary
                                    : isSunday
                                        ? Colors.redAccent
                                        : colorScheme.onSurface,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Google Calendar-style Colored Event Bar + Label
                          if (hasTasks)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3,
                                vertical: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: primaryTaskColor,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                dayTasks.length > 1
                                    ? '${dayTasks.first.subject.code} +${dayTasks.length - 1}'
                                    : dayTasks.first.subject.code,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  height: 1.1,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1),
              ),

              // Selected Date Agenda Header (e.g., "Dec 1")
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    selectedShortLabel,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    selectedTasks.isEmpty
                        ? 'No scheduled tasks'
                        : '${selectedTasks.length} ${selectedTasks.length == 1 ? 'task due' : 'tasks due'}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Selected Day Task Cards (Tap to view Task Details)
              if (selectedTasks.isEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_available_outlined,
                        size: 36,
                        color: colorScheme.outline,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No tasks scheduled on $selectedShortLabel',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...selectedTasks.map((task) {
                  final subjectColor = Color(task.subject.colorValue);

                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    elevation: 0,
                    color: colorScheme.surfaceContainerLow,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: colorScheme.outlineVariant.withValues(alpha: 0.45),
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => _openTaskDetails(task),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Icon(
                              Icons.event_note_rounded,
                              size: 20,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 10),
                            // Vertical Colored Bar (like Google Calendar event bar)
                            Container(
                              width: 4,
                              height: 44,
                              decoration: BoxDecoration(
                                color: subjectColor,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task.title,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      decoration: task.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${task.subject.code} - ${task.subject.name} • ${task.taskType}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            PriorityBadge(
                              label: task.priorityLabel,
                              color: subjectColor,
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}