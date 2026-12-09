import 'package:flutter/material.dart';
import 'data/sample_data.dart';
import 'screens/calendar_screen.dart';
import 'screens/home_screen.dart';
import 'screens/semester_progress_screen.dart';
import 'screens/workload_analyzer_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const WorkloadPlannerApp());
}

class WorkloadPlannerApp extends StatefulWidget {
  const WorkloadPlannerApp({super.key});

  @override
  State<WorkloadPlannerApp> createState() => _WorkloadPlannerAppState();
}

class _WorkloadPlannerAppState extends State<WorkloadPlannerApp> {
  bool _isDarkMode = true;

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniPlan',
      debugShowCheckedModeBanner: false,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      initialRoute: '/',
      routes: {
        '/': (context) => HomeScreen(
              isDarkMode: _isDarkMode,
              onToggleTheme: _toggleTheme,
            ),
        '/calendar': (context) => CalendarScreen(tasks: SampleData.tasks),
        '/analyzer': (context) =>
            WorkloadAnalyzerScreen(tasks: SampleData.tasks),
        '/progress': (context) =>
            SemesterProgressScreen(tasks: SampleData.tasks),
      },
    );
  }
}