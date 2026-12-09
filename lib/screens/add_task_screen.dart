import 'package:flutter/material.dart';
import '../models/subject.dart';
import '../models/task.dart';

class AddTaskScreen extends StatefulWidget {
  final List<Subject> subjects;
  final AcademicTask? existingTask;

  const AddTaskScreen({
    super.key,
    required this.subjects,
    this.existingTask,
  });

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _hoursController;
  late Subject _selectedSubject;
  String _selectedType = 'Assignment';
  int _selectedDifficulty = 3;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 2));

  final List<String> _taskTypes = [
    'Assignment',
    'Quiz',
    'Project',
    'Examination',
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.existingTask?.title ?? '',
    );
    _hoursController = TextEditingController(
      text: widget.existingTask?.estimatedHours.toString() ?? '',
    );
    _selectedSubject = widget.existingTask?.subject ?? widget.subjects.first;
    _selectedType = widget.existingTask?.taskType ?? 'Assignment';
    _selectedDifficulty = widget.existingTask?.difficulty ?? 3;
    _selectedDate = widget.existingTask?.deadline ??
        DateTime.now().add(const Duration(days: 2));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveForm() {
    if (_formKey.currentState!.validate()) {
      final resultTask = AcademicTask(
        id: widget.existingTask?.id ??
            'TSK${DateTime.now().millisecondsSinceEpoch}',
        title: _titleController.text.trim(),
        subject: _selectedSubject,
        taskType: _selectedType,
        deadline: _selectedDate,
        estimatedHours: double.parse(_hoursController.text.trim()),
        difficulty: _selectedDifficulty,
        isCompleted: widget.existingTask?.isCompleted ?? false,
      );
      Navigator.pop(context, resultTask);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingTask != null;
    final formattedDate =
        '${_selectedDate.month}/${_selectedDate.day}/${_selectedDate.year}';

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Academic Task' : 'Add Academic Task'),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Task Title',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.assignment),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a task title';
                }
                if (value.trim().length < 3) {
                  return 'Title must be at least 3 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Subject>(
              value: _selectedSubject,
              decoration: const InputDecoration(
                labelText: 'Subject',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.book),
              ),
              items: widget.subjects.map((sub) {
                return DropdownMenuItem(
                  value: sub,
                  child: Text(sub.shortLabel),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedSubject = val);
                }
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedType,
              decoration: const InputDecoration(
                labelText: 'Task Type',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.category),
              ),
              items: _taskTypes.map((type) {
                return DropdownMenuItem(
                  value: type,
                  child: Text(type),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedType = val);
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _hoursController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Estimated Completion Time (Hours)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.timer),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter estimated hours';
                }
                final parsed = double.tryParse(value.trim());
                if (parsed == null || parsed <= 0) {
                  return 'Enter a valid number greater than 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(4),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Deadline Date',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.calendar_today),
                  suffixIcon: TextButton(
                    onPressed: _pickDate,
                    child: const Text('Select'),
                  ),
                ),
                child: Text(
                  formattedDate,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Difficulty Level: $_selectedDifficulty / 5',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Slider(
              value: _selectedDifficulty.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: '$_selectedDifficulty',
              onChanged: (val) {
                setState(() => _selectedDifficulty = val.toInt());
              },
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saveForm,
              icon: const Icon(Icons.save),
              label: Text(isEditing ? 'Update Task' : 'Save Task'),
            ),
          ],
        ),
      ),
    );
  }
}