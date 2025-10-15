class Course {
  String id;
  String name;
  double parcial1;
  double parcial2;
  double parcial3;

  Course({
    required this.id,
    required this.name,
    this.parcial1 = 0,
    this.parcial2 = 0,
    this.parcial3 = 0,
  });

  double get average => (parcial1 + parcial2 + parcial3) / 3;
}
