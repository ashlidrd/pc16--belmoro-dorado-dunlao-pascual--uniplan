import 'package:flutter/material.dart';
import '../models/subject.dart';
import '../models/task.dart';

class SubjectDetailsScreen extends StatefulWidget {
  final Subject subject;
  final List<AcademicTask> subjectTasks;

  const SubjectDetailsScreen({
    super.key,
    required this.subject,
    required this.subjectTasks,
  });

  @override
  State<SubjectDetailsScreen> createState() => _SubjectDetailsScreenState();
}

class _SubjectDetailsScreenState extends State<SubjectDetailsScreen> {
  late Subject _currentSubject;

  @override
  void initState() {
    super.initState();
    _currentSubject = widget.subject;
  }

  void _showEditSubjectDialog() {
    final codeController = TextEditingController(text: _currentSubject.code);
    final nameController = TextEditingController(text: _currentSubject.name);
    final profController =
        TextEditingController(text: _currentSubject.instructor);
    final schedController =
        TextEditingController(text: _currentSubject.schedule);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Subject'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: codeController,
                decoration: const InputDecoration(labelText: 'Subject Code'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Subject Name'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: profController,
                decoration: const InputDecoration(labelText: 'Instructor'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: schedController,
                decoration: const InputDecoration(labelText: 'Schedule'),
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
              if (codeController.text.trim().isNotEmpty &&
                  nameController.text.trim().isNotEmpty) {
                setState(() {
                  _currentSubject = Subject(
                    id: _currentSubject.id,
                    code: codeController.text.trim(),
                    name: nameController.text.trim(),
                    instructor: profController.text.trim().isEmpty
                        ? 'TBA'
                        : profController.text.trim(),
                    schedule: schedController.text.trim().isEmpty
                        ? 'TBA'
                        : schedController.text.trim(),
                    colorValue: _currentSubject.colorValue,
                  );
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Subject details updated')),
                );
              }
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final subjectColor = Color(_currentSubject.colorValue);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, _currentSubject);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_currentSubject.code),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, _currentSubject),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit Subject',
              onPressed: _showEditSubjectDialog,
            ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        subjectColor,
                        subjectColor.withValues(alpha: 0.78),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Hero(
                        tag: 'subject_${_currentSubject.id}',
                        child: CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.white.withValues(alpha: 0.2),
                          child: Text(
                            _currentSubject.code,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _currentSubject.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Instructor: ${_currentSubject.instructor}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                            Text(
                              'Schedule: ${_currentSubject.schedule}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(
                'Related Tasks (${widget.subjectTasks.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            Expanded(
              child: widget.subjectTasks.isEmpty
                  ? const Center(
                      child: Text('No tasks assigned to this subject yet.'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: widget.subjectTasks.length,
                      itemBuilder: (context, index) {
                        final task = widget.subjectTasks[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: Icon(
                              task.isCompleted
                                  ? Icons.check_circle
                                  : Icons.pending_actions,
                              color: task.isCompleted
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                            title: Text(
                              task.title,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '${task.taskType} • ${task.estimatedHours} hrs',
                            ),
                            trailing: Chip(
                              label: Text(
                                task.priorityLabel,
                                style: const TextStyle(fontSize: 11),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}