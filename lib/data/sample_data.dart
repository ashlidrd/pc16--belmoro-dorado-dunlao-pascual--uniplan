import '../models/subject.dart';
import '../models/task.dart';

class SampleData {
  static const curriculumSubjects = [
    {'code': 'PC16', 'name': 'Mobile Development'},
    {'code': 'IT311', 'name': 'Fundamentals of Data Mining'},
    {'code': 'IT312', 'name': 'Python Programming 2'},
    {'code': 'IT313', 'name': 'IT Elective 2'},
    {'code': 'IAS302', 'name': 'Information Assurance and Security 2'},
    {'code': 'NET302', 'name': 'Computer Networking 2'},
  ];

  static List<Subject> subjects = [
    Subject(
      id: 'SUB1',
      name: 'Mobile Development',
      code: 'PC16',
      instructor: 'Prof. Joemel Atiga',
      schedule: 'Mon / Thu • 1:00 PM - 2:30 PM',
      colorValue: 0xFF1E3A8A,
    ),
    Subject(
      id: 'SUB2',
      name: 'Fundamentals of Data Mining',
      code: 'IT311',
      instructor: 'Prof. Santos',
      schedule: 'Tue / Fri • 9:00 AM - 10:30 AM',
      colorValue: 0xFF0D9488,
    ),
    Subject(
      id: 'SUB3',
      name: 'Python Programming 2',
      code: 'IT312',
      instructor: 'Prof. Reyes',
      schedule: 'Wed • 1:00 PM - 4:00 PM',
      colorValue: 0xFF4F46E5,
    ),
    Subject(
      id: 'SUB4',
      name: 'IT Elective 2',
      code: 'IT313',
      instructor: 'Prof. Cruz',
      schedule: 'Thu • 3:00 PM - 6:00 PM',
      colorValue: 0xFFD97706,
    ),
    Subject(
      id: 'SUB5',
      name: 'Information Assurance and Security 2',
      code: 'IAS302',
      instructor: 'Prof. Mendoza',
      schedule: 'Tue / Fri • 1:00 PM - 2:30 PM',
      colorValue: 0xFFDC2626,
    ),
    Subject(
      id: 'SUB6',
      name: 'Computer Networking 2',
      code: 'NET302',
      instructor: 'Prof. Bautista',
      schedule: 'Sat • 8:00 AM - 11:00 AM',
      colorValue: 0xFF7C3AED,
    ),
  ];

  static List<AcademicTask> tasks = [
    AcademicTask(
      id: 'TSK1',
      title: 'Milestone 3 Flutter App Checking',
      subject: subjects[0],
      taskType: 'Project',
      deadline: DateTime.now().add(const Duration(days: 1)),
      estimatedHours: 5.0,
      difficulty: 4,
      isCompleted: false,
    ),
    AcademicTask(
      id: 'TSK2',
      title: 'Dataset Preprocessing & Cleaning Lab',
      subject: subjects[1],
      taskType: 'Assignment',
      deadline: DateTime.now().add(const Duration(days: 3)),
      estimatedHours: 3.5,
      difficulty: 3,
      isCompleted: false,
    ),
    AcademicTask(
      id: 'TSK3',
      title: 'OOP & File Handling Practical Exam',
      subject: subjects[2],
      taskType: 'Exam',
      deadline: DateTime.now().add(const Duration(days: 5)),
      estimatedHours: 4.0,
      difficulty: 4,
      isCompleted: false,
    ),
    AcademicTask(
      id: 'TSK4',
      title: 'Network Security Policy Case Study',
      subject: subjects[4],
      taskType: 'Project',
      deadline: DateTime.now().add(const Duration(days: 7)),
      estimatedHours: 4.5,
      difficulty: 4,
      isCompleted: false,
    ),
    AcademicTask(
      id: 'TSK5',
      title: 'VLAN & Subnetting Packet Tracer Activity',
      subject: subjects[5],
      taskType: 'Assignment',
      deadline: DateTime.now().subtract(const Duration(days: 2)),
      estimatedHours: 2.5,
      difficulty: 2,
      isCompleted: true,
    ),
  ];
}