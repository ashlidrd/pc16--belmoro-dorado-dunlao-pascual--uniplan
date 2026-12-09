# UniPlan: Academic Workload Planner

An offline-capable standalone Flutter application that helps college students organize their subjects, class schedules, and academic tasks while analyzing daily and weekly workload levels.

## Group Members (BSIT 3.6)
- **Belmoro, Marnille Joy M.**
- **Dorado, Ashley Joeana A.**
- **Dunlao, Anne Gelleen A.**
- **Pascual, Kathleen Jersey S.**

## Project Links
- **GitHub Repository:** https://github.com/ashlidrd/pc16--belmoro-dorado-dunlao-pascual--uniplan
- **Live Web Deployment:** https://ashlidrd.github.io/pc16-workload-planner/
- **Demo Video:** *[Ilagay dito ang Google Drive link ni Joy kapag uploaded na]*

## Target User and Problem
- **Target Users:** College students handling multiple subjects, assignments, quizzes, projects, and examinations each semester.
- **Problem:** Students often lose track of overlapping deadlines announced across different classes, leading to last-minute cramming and uneven study schedules.

## Features (Must-Have Checklist)
- [x] **Subject Management:** View enrolled subjects with course code, instructor, schedule, and linked tasks.
- [x] **Task Management:** Add, update, search, filter, and swipe-to-delete (with confirmation SnackBar) academic tasks with real-time form validation.
- [x] **Academic Calendar:** View upcoming assignments, quizzes, projects, and exams organized by deadline dates with clear empty state handling.
- [x] **Workload Analyzer:** Calculates daily and weekly workload scores (`estimatedHours × difficulty`) with asynchronous recalculation and task prioritization.
- [x] **Deadline Alerts & Task Prioritization:** Highlights overdue and high-priority tasks due soon.
- [x] **Semester Progress:** Tracks completed, pending, and overdue requirements with animated visual progress indicators.
- [x] **Light & Dark Theme:** Seamless switching between Cobalt Light and Midnight Slate Dark themes.

## Application Screens
1. **Dashboard (`home_screen.dart`)** – Overview of workload index, summary counters, and quick navigation.
2. **My Subjects (`home_screen.dart` – Subjects Tab)** – List of enrolled courses with schedules and instructors.
3. **Subject Details (`subject_details_screen.dart`)** – Course metadata and linked requirements.
4. **Academic Calendar (`calendar_screen.dart`)** – Interactive date selector with task list and empty state view.
5. **Task Manager (`home_screen.dart` – Tasks Tab)** – Searchable and filterable list of all tasks.
6. **Add / Edit Task (`add_task_screen.dart`)** – Validated form for creating and updating academic requirements.
7. **Task Details (`task_details_screen.dart`)** – Detailed task view with calculated workload score and quick status toggle.
8. **Workload Analyzer (`workload_analyzer_screen.dart`)** – Asynchronous workload recalculation and priority ranking.
9. **Semester Progress (`semester_progress_screen.dart`)** – Animated completion bar and status breakdown.

## How to Run
1. **Flutter Version:** Flutter 3.x (Stable / Web & Android compatible)
2. Clone this repository:
   ```bash
   git clone [https://github.com/ashlidrd/pc16--belmoro-dorado-dunlao-pascual--uniplan.git](https://github.com/ashlidrd/pc16--belmoro-dorado-dunlao-pascual--uniplan.git)
   cd pc16--belmoro-dorado-dunlao-pascual--uniplan

   ## Folder Structure
- `lib/models/` - Data models (`Subject`, `AcademicTask`)
- `lib/screens/` - UI screens
- `lib/widgets/` - Reusable custom widgets
- `lib/theme/` - Light and dark themes
- `lib/data/` - Preloaded sample data