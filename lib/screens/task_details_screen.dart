import 'package:flutter/material.dart';
import '../models/subject.dart';
import '../models/task.dart';
import 'add_task_screen.dart';

class TaskDetailsScreen extends StatefulWidget {
  final AcademicTask task;
  final List<Subject> subjects;

  const TaskDetailsScreen({
    super.key,
    required this.task,
    required this.subjects,
  });

  @override
  State<TaskDetailsScreen> createState() => _TaskDetailsScreenState();
}

class _TaskDetailsScreenState extends State<TaskDetailsScreen> {
  late AcademicTask _currentTask;

  @override
  void initState() {
    super.initState();
    _currentTask = widget.task;
  }

  Future<void> _editTask() async {
    final edited = await Navigator.push<AcademicTask>(
      context,
      MaterialPageRoute(
        builder: (_) => AddTaskScreen(
          subjects: widget.subjects,
          existingTask: _currentTask,
        ),
      ),
    );
    if (edited != null) {
      setState(() {
        _currentTask = edited;
      });
    }
  }

  Future<void> _confirmAndDelete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task?'),
        content: Text('Are you sure you want to delete "${_currentTask.title}"?'),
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

    if (confirm == true && mounted) {
      Navigator.pop(context, 'DELETE');
    }
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate =
        '${_currentTask.deadline.month}/${_currentTask.deadline.day}/${_currentTask.deadline.year}';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, _currentTask);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Task Details'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, _currentTask),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Edit Task',
              onPressed: _editTask,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              tooltip: 'Delete Task',
              onPressed: _confirmAndDelete,
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Chip(label: Text(_currentTask.taskType)),
                          const SizedBox(width: 8),
                          Chip(label: Text(_currentTask.priorityLabel)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _currentTask.title,
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text('Subject: ${_currentTask.subject.shortLabel}'),
                      const SizedBox(height: 4),
                      Text('Deadline: $formattedDate'),
                      const SizedBox(height: 4),
                      Text(
                        'Estimated Time: ${_currentTask.estimatedHours} hours',
                      ),
                      const SizedBox(height: 4),
                      Text('Difficulty: ${_currentTask.difficulty} / 5'),
                      const SizedBox(height: 4),
                      Text(
                        'Workload Score: ${_currentTask.calculateWorkloadScore().toStringAsFixed(1)} pts',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Mark as Completed'),
                value: _currentTask.isCompleted,
                onChanged: (val) {
                  setState(() {
                    _currentTask.isCompleted = val;
                  });
                },
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _confirmAndDelete,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete Task'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}