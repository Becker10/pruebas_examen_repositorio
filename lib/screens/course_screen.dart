import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/course.dart';

class CourseScreen extends StatefulWidget {
  final Course course;

  const CourseScreen({super.key, required this.course});

  @override
  State<CourseScreen> createState() => _CourseScreenState();
}

class _CourseScreenState extends State<CourseScreen> {
  late TextEditingController p1Controller;
  late TextEditingController p2Controller;
  late TextEditingController p3Controller;

  @override
  void initState() {
    super.initState();
    p1Controller = TextEditingController(text: widget.course.parcial1.toString());
    p2Controller = TextEditingController(text: widget.course.parcial2.toString());
    p3Controller = TextEditingController(text: widget.course.parcial3.toString());
  }

  @override
  void dispose() {
    p1Controller.dispose();
    p2Controller.dispose();
    p3Controller.dispose();
    super.dispose();
  }

  void _save() {
    setState(() {
      widget.course.parcial1 = double.tryParse(p1Controller.text) ?? 0;
      widget.course.parcial2 = double.tryParse(p2Controller.text) ?? 0;
      widget.course.parcial3 = double.tryParse(p3Controller.text) ?? 0;
    });
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    return Scaffold(
      appBar: AppBar(title: Text(course.name, style: GoogleFonts.lato())),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: p1Controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Parcial 1'),
            ),
            TextField(
              controller: p2Controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Parcial 2'),
            ),
            TextField(
              controller: p3Controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Parcial 3'),
            ),
            const SizedBox(height: 20),
            Text('Promedio: ${course.average.toStringAsFixed(2)}', style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _save, child: Text('Guardar', style: GoogleFonts.lato())),
          ],
        ),
      ),
    );
  }
}
