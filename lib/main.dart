import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'models/student.dart';
import 'models/course.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final student = Student(
      name: 'Gustavo Becker Peña Molina',
      avatarUrl: 'https://cdn-icons-png.flaticon.com/512/3175/3175622.png',
      courses: [
        Course(id: 'c1', name: 'Programacion de Desarrollo Movil II'),
        Course(id: 'c2', name: 'Dearrollo de Portales Web II'),
        Course(id: 'c3', name: 'Ingles IV'),
        Course(id: 'c4', name: 'Planeacion de Calidad'),
        Course(
          id: 'c5',
          name: 'Gestion y estandares de Tecnologia e Ingenieria',
        ),
        Course(id: 'c6', name: 'Seminario de Hardware y Software'),
      ],
    );

    return MaterialApp(
      title: 'Mi_Control_Académico',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        textTheme: GoogleFonts.latoTextTheme(Theme.of(context).textTheme),
        useMaterial3: true,
      ),
      home: HomeScreen(student: student),
    );
  }
}
