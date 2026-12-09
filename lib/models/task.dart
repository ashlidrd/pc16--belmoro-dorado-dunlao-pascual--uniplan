import 'subject.dart';

class AcademicTask {
  final String id;
  String title;
  Subject subject;
  String taskType;
  DateTime deadline;
  double estimatedHours;
  int difficulty;
  bool isCompleted;

  AcademicTask({
    required this.id,
    required this.title,
    required this.subject,
    required this.taskType,
    required this.deadline,
    required this.estimatedHours,
    required this.difficulty,
    this.isCompleted = false,
  });

  double calculateWorkloadScore() {
    return estimatedHours * difficulty;
  }

  String get priorityLabel {
    final daysLeft = deadline.difference(DateTime.now()).inDays;
    final score = calculateWorkloadScore();
    if (isCompleted) return 'Completed';
    if (daysLeft < 0) return 'Overdue';
    if (daysLeft <= 2 || score >= 15) return 'High Priority';
    if (daysLeft <= 5 || score >= 8) return 'Medium';
    return 'Low';
  }
}