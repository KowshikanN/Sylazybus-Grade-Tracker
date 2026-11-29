import 'package:flutter/material.dart';

import '../../data_models/course_model.dart';
import '../../services/database_service.dart';
import '../../theme/application_theme.dart';
import 'add_course_screen.dart';
import 'course_grades_screen.dart';

class GradeTrackerUI extends StatefulWidget {
  const GradeTrackerUI({super.key});

  @override
  State<GradeTrackerUI> createState() => GradeTrackerUIState();
}

// Public (no underscore) so main_scaffold can call loadCourses() via a GlobalKey
class GradeTrackerUIState extends State<GradeTrackerUI> {
  List<Course> _courses = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    loadCourses();
  }

  // Pulls every course + its assessments from SQLite
  Future<void> loadCourses() async {
    final courses = await DatabaseService.instance.getCourses();
    if (!mounted) return;
    setState(() {
      _courses = courses;
      _loading = false;
    });
  }

  Future<void> _openAddCourse() async {
    // AddCourseScreen saves to the DB itself, returns true if it did
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const AddCourseScreen()),
    );
    if (added == true) await loadCourses();
  }

  Future<void> _openCourse(Course course) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CourseGradesScreen(course: course),
      ),
    );
    // Grades may have changed or the course may have been deleted
    await loadCourses();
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
        Expanded(child: _buildBody()),
      ],
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_courses.isEmpty) {
      return const Center(
        child: Text(
          'No courses yet.\nAdd one or scan a course outline.',
          textAlign: TextAlign.center,
          style: TextStyle(color: SylazyTheme.greyText),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _courses.length,
      itemBuilder: (context, index) {
        final course = _courses[index];
        final grade = course.currentGrade;
        final gradeText = grade == null ? '--' : '${grade.toStringAsFixed(1)}%';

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
    );
  }
}
