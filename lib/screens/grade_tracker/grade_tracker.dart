import 'package:flutter/material.dart';

import '../../data_models/course.dart';
import '../../theme/application_theme.dart';
import 'add_course_screen.dart';
import 'course_grades_screen.dart';

class GradeTrackerUI extends StatefulWidget {
  const GradeTrackerUI({super.key});

  @override
  State<GradeTrackerUI> createState() => _GradeTrackerUIState();
}

class _GradeTrackerUIState extends State<GradeTrackerUI> {
  // Fake data for now. Will come from the database later
  final List<Course> _courses = [
    Course(
      code: 'CIS*4030',
      name: 'Mobile Computing',
      semester: 'F26',
      assessments: [
        Assessment(
          name: 'A1',
          weight: 20,
          grade: 80,
          dueDate: DateTime(2026, 10, 5),
        ),
        Assessment(
          name: 'Midterm',
          weight: 30,
          grade: 70,
          dueDate: DateTime(2026, 10, 22),
        ),
        Assessment(name: 'Final', weight: 50, dueDate: DateTime(2026, 12, 10)),
      ],
    ),
  ];

  Future<void> _openAddCourse() async {
    // Opens the Add Course page and waits for it to close
    final newCourse = await Navigator.push<Course>(
      context,
      MaterialPageRoute(builder: (context) => const AddCourseScreen()),
    );

    if (newCourse == null) return; // user backed out without confirming

    setState(() {
      _courses.add(newCourse);
    });
  }

  Future<void> _openCourse(Course course) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CourseGradesScreen(course: course),
      ),
    );

    if (!mounted) return;
    // Refresh in case grades were changed on the course page
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header row: "Your Courses" + Add button
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Your Courses',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              FilledButton.icon(
                onPressed: _openAddCourse,
                icon: const Icon(Icons.add),
                label: const Text('Add Course'),
              ),
            ],
          ),
        ),

        // Course list fills the rest of the screen
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _courses.length,
            itemBuilder: (context, index) {
              final course = _courses[index];
              final grade = course.currentGrade;
              final gradeText = grade == null
                  ? '--'
                  : '${grade.toStringAsFixed(1)}%';

              return Card(
                color: SylazyTheme.cardGrey,
                margin: const EdgeInsets.only(bottom: 12),
                clipBehavior: Clip.antiAlias, // keeps tap ripple inside card
                child: InkWell(
                  onTap: () => _openCourse(course),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${course.code} - ${course.name}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Current Average: $gradeText',
                          style: const TextStyle(color: SylazyTheme.greyText),
                        ),
                        Text(
                          'Weight Completed: ${course.weightCompleted.toStringAsFixed(0)}%',
                          style: const TextStyle(color: SylazyTheme.greyText),
                        ),
                        // Only show semester if one was entered
                        if (course.semester.isNotEmpty)
                          Align(
                            alignment: Alignment.bottomRight,
                            child: Text(
                              course.semester,
                              style: const TextStyle(
                                color: SylazyTheme.lavenderAccent,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
