class Subject {
  final String id;
  final String name;
  final String code;
  final String instructor;
  final String schedule;
  final int colorValue;

  Subject({
    required this.id,
    required this.name,
    required this.code,
    required this.instructor,
    required this.schedule,
    required this.colorValue,
  });

  String get shortLabel => '$code - $name';
}