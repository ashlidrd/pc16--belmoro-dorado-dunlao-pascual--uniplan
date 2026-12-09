import 'package:flutter/material.dart';
import '../data/sample_data.dart';
import '../models/subject.dart';
import '../models/task.dart';
import '../widgets/stat_box.dart';
import '../widgets/subject_card.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';
import 'calendar_screen.dart';
import 'semester_progress_screen.dart';
import 'subject_details_screen.dart';
import 'task_details_screen.dart';
import 'workload_analyzer_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _studentName = 'BSIT Student';
  String _semesterLabel = '1st Semester • SY 2026-2027';
  String _searchQuery = '';
  String _filterStatus = 'All';

  late List<Subject> _subjects;
  late List<AcademicTask> _tasks;

  final List<int> _subjectColors = [
    0xFF163872,
    0xFF0D9488,
    0xFF4F46E5,
    0xFFD97706,
    0xFFDC2626,
    0xFF7C3AED,
  ];

  @override
  void initState() {
    super.initState();
    _subjects = List.from(SampleData.subjects);
    _tasks = List.from(SampleData.tasks);
  }

  void _clearTasksOnly() {
    ScaffoldMessenger.of(context).clearSnackBars();
    setState(() {
      _tasks.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
        content: Text('All tasks cleared. You can now add fresh tasks.'),
      ),
    );
  }

  void _clearAllData() {
    ScaffoldMessenger.of(context).clearSnackBars();
    setState(() {
      _subjects.clear();
      _tasks.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
        content: Text('All subjects and tasks cleared (Empty State active)'),
      ),
    );
  }

  void _restoreDemoData() {
    ScaffoldMessenger.of(context).clearSnackBars();
    setState(() {
      _subjects = List.from(SampleData.subjects);
      _tasks = List.from(SampleData.tasks);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
        content: Text('Demo subjects and tasks restored'),
      ),
    );
  }

  Future<void> _openAddTask() async {
    if (_subjects.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('No Subjects Yet'),
          content: const Text(
            'Please add at least one subject first before creating a task.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Close'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() => _selectedIndex = 1);
                _showAddSubjectDialog();
              },
              child: const Text('Add Subject'),
            ),
          ],
        ),
      );
      return;
    }

    final newTask = await Navigator.push<AcademicTask>(
      context,
      MaterialPageRoute(
        builder: (_) => AddTaskScreen(subjects: _subjects),
      ),
    );
    if (newTask != null) {
      setState(() {
        _tasks.add(newTask);
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            content: Text('Task "${newTask.title}" saved'),
          ),
        );
      }
    }
  }

  Future<void> _openTaskDetails(AcademicTask task, int index) async {
    final result = await Navigator.push<dynamic>(
      context,
      MaterialPageRoute(
        builder: (_) => TaskDetailsScreen(
          task: task,
          subjects: _subjects,
        ),
      ),
    );
    if (result == 'DELETE') {
      _deleteTask(index);
    } else if (result is AcademicTask) {
      setState(() {
        _tasks[index] = result;
      });
    }
  }

  Future<void> _openSubjectDetails(Subject subject, int index) async {
    final relatedTasks =
        _tasks.where((t) => t.subject.id == subject.id).toList();
    final updatedSubject = await Navigator.push<Subject>(
      context,
      MaterialPageRoute(
        builder: (_) => SubjectDetailsScreen(
          subject: subject,
          subjectTasks: relatedTasks,
        ),
      ),
    );
    if (updatedSubject != null) {
      setState(() {
        _subjects[index] = updatedSubject;
        for (final t in _tasks) {
          if (t.subject.id == updatedSubject.id) {
            t.subject = updatedSubject;
          }
        }
      });
    }
  }

  void _toggleComplete(int index) {
    setState(() {
      _tasks[index].isCompleted = !_tasks[index].isCompleted;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          _tasks[index].isCompleted
              ? 'Marked "${_tasks[index].title}" as Completed'
              : 'Marked "${_tasks[index].title}" as Pending',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<bool> _confirmDeleteTask(AcademicTask task) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task?'),
        content: Text('Are you sure you want to remove "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _deleteTask(int index) {
    final removed = _tasks[index];
    setState(() {
      _tasks.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        content: Text('Deleted "${removed.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              _tasks.insert(index, removed);
            });
          },
        ),
      ),
    );
  }

  void _showAboutSheet() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'assets/images/full_logo.png',
                  width: 110,
                  height: 110,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Column(
                children: [
                  Text(
                    'UniPlan',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Academic Workload Planner • PC16',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'About This Application',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'An offline student planner designed to organize enrolled subjects, class schedules, and academic deadlines in one place. Its built-in Workload Analyzer evaluates deadlines, estimated hours, and task difficulty so college students can spot busy weeks early and manage their study time effectively.',
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: colorScheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Development Team (NTC – SOAST)',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text('Belmoro, Marnille Joy'),
                  const Text('Dorado, Ashley Joeana'),
                  const Text('Dunlao, Anne Gelleen'),
                  const Text('Pascual, Kathleen Jersey'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Close'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSettingsSheet() {
    final nameController = TextEditingController(text: _studentName);
    final semController = TextEditingController(text: _semesterLabel);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      'assets/images/app_logo.png',
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'UniPlan Preferences',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Student Name / Section',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: semController,
                decoration: const InputDecoration(
                  labelText: 'Academic Term',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.school_outlined),
                ),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Dark Mode Appearance'),
                subtitle: const Text('Switch between Light and Dark theme'),
                value: widget.isDarkMode,
                onChanged: (_) {
                  widget.onToggleTheme();
                  Navigator.pop(ctx);
                },
              ),
              const Divider(height: 24),
              Text(
                'Demo Data Controls',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        _clearTasksOnly();
                      },
                      icon: const Icon(Icons.playlist_remove, size: 18),
                      label: const Text('Clear Tasks'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade600,
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        _clearAllData();
                      },
                      icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                      label: const Text('Clear All'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    _restoreDemoData();
                  },
                  icon: const Icon(Icons.restore_rounded, size: 18),
                  label: const Text('Restore Demo Data'),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    setState(() {
                      if (nameController.text.trim().isNotEmpty) {
                        _studentName = nameController.text.trim();
                      }
                      if (semController.text.trim().isNotEmpty) {
                        _semesterLabel = semController.text.trim();
                      }
                    });
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        behavior: SnackBarBehavior.floating,
                        duration: Duration(seconds: 2),
                        content: Text('Preferences saved'),
                      ),
                    );
                  },
                  child: const Text('Save Preferences'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddSubjectDialog() {
    const dayOptions = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    final selectedDays = <String>{'Mon', 'Thu'};
    TimeOfDay startTime = const TimeOfDay(hour: 13, minute: 0);
    TimeOfDay endTime = const TimeOfDay(hour: 14, minute: 30);

    String selectedPreset = SampleData.curriculumSubjects.first['name']!;
    final codeController = TextEditingController(
      text: SampleData.curriculumSubjects.first['code']!,
    );
    final customNameController = TextEditingController();
    final profController = TextEditingController();

    String formatTime(TimeOfDay t) {
      final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
      final minute = t.minute.toString().padLeft(2, '0');
      final period = t.period == DayPeriod.am ? 'AM' : 'PM';
      return '$hour:$minute $period';
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final isCustom = selectedPreset == 'Other (Custom Subject)';
          final orderedDays =
              dayOptions.where((d) => selectedDays.contains(d)).toList();
          final previewSchedule = orderedDays.isEmpty
              ? 'Select class days'
              : '${orderedDays.join(' / ')} • ${formatTime(startTime)} - ${formatTime(endTime)}';

          return AlertDialog(
            title: const Text('Add New Subject'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    value: selectedPreset,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Select Subject',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      ...SampleData.curriculumSubjects.map(
                        (item) => DropdownMenuItem<String>(
                          value: item['name'],
                          child: Text(
                            item['name']!,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const DropdownMenuItem<String>(
                        value: 'Other (Custom Subject)',
                        child: Text('Other (Custom Subject)'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setDialogState(() {
                        selectedPreset = value;
                        final match = SampleData.curriculumSubjects
                            .where((e) => e['name'] == value)
                            .toList();
                        if (match.isNotEmpty) {
                          codeController.text = match.first['code']!;
                        } else {
                          codeController.clear();
                        }
                      });
                    },
                  ),
                  if (isCustom) ...[
                    const SizedBox(height: 10),
                    TextField(
                      controller: customNameController,
                      decoration: const InputDecoration(
                        labelText: 'Custom Subject Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextField(
                    controller: codeController,
                    decoration: const InputDecoration(
                      labelText: 'Subject Code',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: profController,
                    decoration: const InputDecoration(
                      labelText: 'Instructor Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Class Days',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: dayOptions.map((day) {
                      final active = selectedDays.contains(day);
                      return FilterChip(
                        label: Text(day),
                        selected: active,
                        onSelected: (val) {
                          setDialogState(() {
                            if (val) {
                              selectedDays.add(day);
                            } else {
                              selectedDays.remove(day);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Class Time',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: startTime,
                            );
                            if (picked != null) {
                              setDialogState(() => startTime = picked);
                            }
                          },
                          icon: const Icon(Icons.access_time, size: 16),
                          label: Text(formatTime(startTime)),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6),
                        child: Text('to'),
                      ),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: endTime,
                            );
                            if (picked != null) {
                              setDialogState(() => endTime = picked);
                            }
                          },
                          icon: const Icon(Icons.access_time, size: 16),
                          label: Text(formatTime(endTime)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Schedule: $previewSchedule',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  final finalName = isCustom
                      ? customNameController.text.trim()
                      : selectedPreset;
                  final finalCode = codeController.text.trim();

                  if (finalName.isEmpty || finalCode.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        behavior: SnackBarBehavior.floating,
                        duration: Duration(seconds: 2),
                        content:
                            Text('Please complete the subject name and code'),
                      ),
                    );
                    return;
                  }

                  final finalSchedule = orderedDays.isEmpty
                      ? 'TBA'
                      : '${orderedDays.join(' / ')} • ${formatTime(startTime)} - ${formatTime(endTime)}';

                  final pickedColor =
                      _subjectColors[_subjects.length % _subjectColors.length];

                  setState(() {
                    _subjects.add(
                      Subject(
                        id: 'SUB${DateTime.now().millisecondsSinceEpoch}',
                        name: finalName,
                        code: finalCode,
                        instructor: profController.text.trim().isEmpty
                            ? 'TBA'
                            : profController.text.trim(),
                        schedule: finalSchedule,
                        colorValue: pickedColor,
                      ),
                    );
                  });
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 2),
                      content: Text('Added subject $finalCode - $finalName'),
                    ),
                  );
                },
                child: const Text('Save Subject'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDashboardTab() {
    final pendingTasks = _tasks.where((t) => !t.isCompleted).toList();
    final completedCount = _tasks.where((t) => t.isCompleted).length;
    final totalScore = pendingTasks.fold<double>(
      0,
      (sum, item) => sum + item.calculateWorkloadScore(),
    );

    String loadBadge = 'Light Load';
    if (totalScore >= 35) {
      loadBadge = 'Heavy Load';
    } else if (totalScore >= 18) {
      loadBadge = 'Moderate Load';
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 90),
      children: [
        Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF163872), Color(0xFF28559A)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Hello, $_studentName',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      loadBadge,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                _semesterLabel,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Current Workload Index: ${totalScore.toStringAsFixed(1)} pts across ${pendingTasks.length} pending tasks',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.95),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              StatBox(
                label: 'Subjects',
                value: '${_subjects.length}',
                icon: Icons.menu_book_rounded,
                color: const Color(0xFF163872),
              ),
              const SizedBox(width: 8),
              StatBox(
                label: 'Pending',
                value: '${pendingTasks.length}',
                icon: Icons.pending_actions_rounded,
                color: const Color(0xFFD97706),
              ),
              const SizedBox(width: 8),
              StatBox(
                label: 'Completed',
                value: '$completedCount',
                icon: Icons.check_circle_rounded,
                color: const Color(0xFF059669),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.analytics_outlined, size: 18),
                label: const Text('Workload Analyzer'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => WorkloadAnalyzerScreen(tasks: _tasks),
                    ),
                  );
                },
              ),
              ActionChip(
                avatar: const Icon(Icons.calendar_month_outlined, size: 18),
                label: const Text('Calendar'),
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CalendarScreen(
                        tasks: _tasks,
                        subjects: _subjects,
                        onTaskUpdated: (_) => setState(() {}),
                      ),
                    ),
                  );
                  setState(() {});
                },
              ),
              ActionChip(
                avatar: const Icon(Icons.pie_chart_outline, size: 18),
                label: const Text('Progress'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SemesterProgressScreen(tasks: _tasks),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Upcoming Tasks',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                'Double-tap to complete',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        if (_tasks.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Image.asset(
                  'assets/images/empty_tasks.png',
                  width: 96,
                  height: 96,
                ),
                const SizedBox(height: 12),
                const Text('No tasks yet. Tap + Add Task to add one.'),
              ],
            ),
          )
        else
          ...List.generate(_tasks.length, (index) {
            final task = _tasks[index];
            return TaskCard(
              task: task,
              onTap: () => _openTaskDetails(task, index),
              onDoubleTap: () => _toggleComplete(index),
            );
          }),
      ],
    );
  }

  Widget _buildSubjectsTab() {
    return _subjects.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/study_banner.png',
                  width: 96,
                  height: 96,
                ),
                const SizedBox(height: 12),
                const Text('No subjects added yet.'),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 90),
            itemCount: _subjects.length,
            itemBuilder: (context, index) {
              final subject = _subjects[index];
              final relatedTasks =
                  _tasks.where((t) => t.subject.id == subject.id).toList();

              return SubjectCard(
                subject: subject,
                taskCount: relatedTasks.length,
                onTap: () => _openSubjectDetails(subject, index),
                onLongPress: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text('Remove ${subject.code}?'),
                      content: const Text(
                        'This will remove the subject from your list.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.red,
                          ),
                          onPressed: () {
                            setState(() {
                              _subjects.removeAt(index);
                            });
                            Navigator.pop(ctx);
                          },
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
  }

  Widget _buildTasksTab() {
    final filteredTasks = _tasks.where((task) {
      final matchesSearch = task.title
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          task.subject.code.toLowerCase().contains(_searchQuery.toLowerCase());
      if (!matchesSearch) return false;
      if (_filterStatus == 'Pending') return !task.isCompleted;
      if (_filterStatus == 'Completed') return task.isCompleted;
      if (_filterStatus == 'High Priority') {
        return task.priorityLabel == 'High Priority' ||
            task.priorityLabel == 'Overdue';
      }
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: TextField(
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              hintText: 'Search tasks or subject code...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: ['All', 'Pending', 'High Priority', 'Completed']
                .map(
                  (status) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(status),
                      selected: _filterStatus == status,
                      onSelected: (_) {
                        setState(() => _filterStatus = status);
                      },
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: filteredTasks.isEmpty
              ? const Center(
                  child: Text('No matching tasks found.'),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 4, bottom: 90),
                  itemCount: filteredTasks.length,
                  itemBuilder: (context, index) {
                    final task = filteredTasks[index];
                    final originalIndex = _tasks.indexOf(task);
                    return Dismissible(
                      key: ValueKey(task.id),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) => _confirmDeleteTask(task),
                      background: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.shade600,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => _deleteTask(originalIndex),
                      child: TaskCard(
                        task: task,
                        onTap: () => _openTaskDetails(task, originalIndex),
                        onDoubleTap: () => _toggleComplete(originalIndex),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildDashboardTab(),
      _buildSubjectsTab(),
      _buildTasksTab(),
    ];

    final titles = [
      'UniPlan',
      'My Subjects',
      'Task Manager',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/app_logo.png',
                width: 34,
                height: 34,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                titles[_selectedIndex],
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline_rounded),
            tooltip: 'About UniPlan',
            onPressed: _showAboutSheet,
          ),
          IconButton(
            icon: Icon(widget.isDarkMode ? Icons.light_mode : Icons.dark_mode),
            tooltip: 'Toggle Theme',
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Preferences',
            onPressed: _showSettingsSheet,
          ),
        ],
      ),
      body: pages[_selectedIndex],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _selectedIndex == 1 ? _showAddSubjectDialog : _openAddTask,
        icon: const Icon(Icons.add),
        label: Text(_selectedIndex == 1 ? 'Add Subject' : 'Add Task'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) {
          setState(() => _selectedIndex = idx);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.book_outlined),
            selectedIcon: Icon(Icons.book),
            label: 'Subjects',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Tasks',
          ),
        ],
      ),
    );
  }
}