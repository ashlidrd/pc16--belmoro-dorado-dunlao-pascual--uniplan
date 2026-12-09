import 'package:flutter/material.dart';
import '../models/task.dart';

class WorkloadAnalyzerScreen extends StatefulWidget {
  final List<AcademicTask> tasks;

  const WorkloadAnalyzerScreen({super.key, required this.tasks});

  @override
  State<WorkloadAnalyzerScreen> createState() => _WorkloadAnalyzerScreenState();
}

class _WorkloadAnalyzerScreenState extends State<WorkloadAnalyzerScreen> {
  bool _isAnalyzing = true;

  @override
  void initState() {
    super.initState();
    _runAnalysis();
  }

  Future<void> _runAnalysis() async {
    setState(() => _isAnalyzing = true);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      setState(() => _isAnalyzing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingTasks = widget.tasks.where((t) => !t.isCompleted).toList();
    pendingTasks.sort(
      (a, b) => b.calculateWorkloadScore().compareTo(a.calculateWorkloadScore()),
    );

    final totalScore = pendingTasks.fold<double>(
      0,
      (sum, item) => sum + item.calculateWorkloadScore(),
    );

    String statusText = 'Light Workload';
    Color statusColor = Colors.green;
    if (totalScore >= 35) {
      statusText = 'Heavy Workload — Plan Ahead!';
      statusColor = Colors.red;
    } else if (totalScore >= 18) {
      statusText = 'Moderate Workload';
      statusColor = Colors.orange;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workload Analyzer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _runAnalysis,
          ),
        ],
      ),
      body: _isAnalyzing
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 12),
                  Text('Analyzing upcoming deadlines and task difficulty...'),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Weekly Workload Index',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${totalScore.toStringAsFixed(1)} pts',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: statusColor,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          statusText,
                          style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Prioritized Tasks (Highest Load First)',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                if (pendingTasks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text('No pending tasks. Enjoy your free time!'),
                    ),
                  )
                else
                  ...pendingTasks.map((task) {
                    final score = task.calculateWorkloadScore();
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(task.title),
                        subtitle: Text(
                          '${task.subject.code} • ${task.estimatedHours} hrs × Diff ${task.difficulty}',
                        ),
                        trailing: CircleAvatar(
                          backgroundColor: statusColor.withValues(alpha: 0.15),
                          child: Text(
                            score.toStringAsFixed(0),
                            style: TextStyle(
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
    );
  }
}