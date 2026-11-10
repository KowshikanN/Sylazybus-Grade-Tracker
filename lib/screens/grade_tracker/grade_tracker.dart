import 'package:flutter/material.dart';
import '../../data_models/course.dart';
import '../../theme/application_theme.dart';

class GradeTrackerUI extends StatefulWidget {
  const GradeTrackerUI({super.key});

  @override
  State<GradeTrackerUI> createState() => _GradeTrackerUIState();
}

class _GradeTrackerUIState extends State<GradeTrackerUI> {
  // Fake data for now. Replaced by user input in Step 3
  final List<Course> _courses = [
    Course(
      code: 'CIS*4030',
      name: 'Mobile Computing',
      assessments: [
        Assessment(name: 'A1', weight: 20, grade: 80),
        Assessment(name: 'Midterm', weight: 30, grade: 90),
        Assessment(name: 'Final', weight: 50),
      ],
    ),
    Course(
      code: 'CIS*4020',
      name: 'Data Science',
      assessments: [Assessment(name: 'A1', weight: 25)],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _courses.length,
      itemBuilder: (context, index) {
        final course = _courses[index];
        final grade = course.currentGrade;

        return Card(
          color: SylazyTheme.cardGrey,
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(
              course.code,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              course.name,
              style: const TextStyle(color: SylazyTheme.greyText),
            ),
            trailing: Text(
              grade == null ? '--' : '${grade.toStringAsFixed(1)}%',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: SylazyTheme.lavenderAccent,
              ),
            ),
          ),
        );
      },
    );
  }
}
