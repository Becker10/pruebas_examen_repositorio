import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/student.dart';
import '../models/course.dart';
import 'course_screen.dart';

class HomeScreen extends StatefulWidget {
  final Student student;

  const HomeScreen({super.key, required this.student});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _openCourse(Course course) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => CourseScreen(course: course)));
    setState(() {}); // refresh to show updated averages
  }

  @override
  Widget build(BuildContext context) {
    final student = widget.student;
    return Scaffold(
      appBar: AppBar(
        title: Text('Mi Control Académico', style: GoogleFonts.lato()),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundImage:
                      student.avatarUrl.isNotEmpty
                          ? NetworkImage(student.avatarUrl)
                          : null,
                  child:
                      student.avatarUrl.isEmpty
                          ? Text(
                            student.name.isNotEmpty ? student.name[0] : '?',
                          )
                          : null,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      student.name,
                      style: GoogleFonts.lato(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Promedio general: ${student.overallAverage.toStringAsFixed(2)}',
                      style: GoogleFonts.lato(),
                    ),
                    Text(
                      'Rango: ${student.overallRange}',
                      style: GoogleFonts.lato(),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Clases actuales',
              style: GoogleFonts.lato(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: student.courses.length,
                itemBuilder: (context, index) {
                  final course = student.courses[index];
                  return ListTile(
                    title: Text(course.name, style: GoogleFonts.lato()),
                    subtitle: Text(
                      'Promedio: ${course.average.toStringAsFixed(2)}',
                      style: GoogleFonts.lato(),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _openCourse(course),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
