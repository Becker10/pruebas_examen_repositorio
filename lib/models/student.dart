import 'course.dart';

class Student {
  String name;
  String avatarUrl; // can be local asset or network
  List<Course> courses;

  Student({required this.name, required this.avatarUrl, List<Course>? courses})
      : courses = courses ?? [];

  double get overallAverage {
    if (courses.isEmpty) return 0;
    double total = 0;
    for (var c in courses) {
      total += c.average;
    }
    return total / courses.length;
  }

  String get overallRange {
    final avg = overallAverage;
    if (avg >= 85) return 'Sobresaliente';
    if (avg >= 60) return 'Aprobado';
    return 'Reprobado';
  }
}
