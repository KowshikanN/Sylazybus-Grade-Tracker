import 'package:flutter/material.dart';

import '../../data_models/course_model.dart';
import '../../services/database_service.dart';
import '../../theme/application_theme.dart';
import 'assessment_form_screen.dart';
import 'final_exam_calculator_screen.dart';

class CourseGradesScreen extends StatefulWidget {
  final Course course; // the course that was tapped

  const CourseGradesScreen({super.key, required this.course});

  @override
  State<CourseGradesScreen> createState() => _CourseGradesScreenState();
}

class _CourseGradesScreenState extends State<CourseGradesScreen> {
  // Formats a date like "Oct 19 2026"
  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day} ${date.year}';
  }

  // Shows 20 instead of 20.0, but keeps 4.5 as 4.5
  String _trim(double value) =>
      value % 1 == 0 ? value.toStringAsFixed(0) : value.toString();

  
  final _db = DatabaseService.instance;

  // Re-reads this course's assessments from SQLite after any change
  Future<void> _reload() async {
    final fresh = await _db.getCourseAssessments(widget.course.code);
    if (!mounted) return;
    setState(() => widget.course.assessments = fresh);
  }

  // Total weight of all assessments except [skip]
  double _weightUsedExcept(Assessment? skip) {
    double total = 0;
    for (final a in widget.course.assessments) {
      if (!identical(a, skip)) total += a.weight;
    }
    return total;
  }

Future<void> _addAssessment() async {
    final a = await Navigator.push<Assessment>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AssessmentFormScreen(otherWeight: _weightUsedExcept(null)),
      ),
    );
    if (a == null) return; // backed out

    await _db.addAssessment(
      a.name,
      widget.course.code,
      a.dueDate,
      a.grade,
      a.weight,
    );
    await _reload();
  }

  Future<void> _editAssessment(int index) async {
    final existing = widget.course.assessments[index];

    final updated = await Navigator.push<Assessment>(
      context,
      MaterialPageRoute(
        builder: (context) => AssessmentFormScreen(
          existing: existing,
          otherWeight: _weightUsedExcept(existing),
        ),
      ),
    );
    if (updated == null) return; // backed out

    // The form builds a new object, so carry the DB id over
    updated.id = existing.id;
    await _db.updateAssessment(updated);
    await _reload();
  }

  // Yes/No dialog, returns true if user confirmed
  Future<bool> _confirmDelete(String what) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete $what?'),
        content: const Text('This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _deleteAssessment(Assessment a) async {
    if (!await _confirmDelete(a.name)) return;
    await _db.deleteAssessment(a);
    await _reload();
  }

  Future<void> _deleteCourse() async {
    if (!await _confirmDelete(widget.course.code)) return;
    // ON DELETE CASCADE removes its assessments too
    await _db.deleteCourse(widget.course.code);
    if (!mounted) return;
    Navigator.pop(context); // grade tracker reloads on return
  }

  void _openCalculator() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FinalExamCalculatorScreen(course: widget.course),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final course = widget.course;
    final grade = course.currentGrade;
    final gradeText = grade == null ? '--' : '${grade.toStringAsFixed(1)}%';

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Column(
          children: [
            Text(course.code),
            Text(
              course.name,
              style: const TextStyle(fontSize: 14, color: SylazyTheme.greyText),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Delete Course',
            onPressed: _deleteCourse,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildStandingCard(course, gradeText),
          const SizedBox(height: 24),

          // Deliverables header + Add button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Deliverables',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              FilledButton.icon(
                onPressed: _addAssessment,
                icon: const Icon(Icons.add),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 8),

          if (course.assessments.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'No assessments yet.',
                textAlign: TextAlign.center,
                style: TextStyle(color: SylazyTheme.greyText),
              ),
            ),

          // One card per assessment (index needed for editing)
          for (var i = 0; i < course.assessments.length; i++)
            _buildAssessmentCard(course.assessments[i], i),
        ],
      ),
    );
  }

  // "Current Course Standing" box at the top
  Widget _buildStandingCard(Course course, String gradeText) {
    return Card(
      color: SylazyTheme.cardGrey,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Current Course Standing',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _buildStatBox('Current Average', gradeText)),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatBox(
                    'Weight Completed',
                    '${_trim(course.weightCompleted)}% / 100%',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _openCalculator,
              child: Text('Final Exam Calculator'),
            ),
          ],
        ),
      ),
    );
  }

  // Small dark box with a label and a big value
  Widget _buildStatBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SylazyTheme.darkBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(color: SylazyTheme.greyText, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // One deliverable card, tap to edit
  Widget _buildAssessmentCard(Assessment assessment, int index) {
    final isGraded = assessment.grade != null;
    final dueText = assessment.dueDate == null
        ? 'No due date'
        : 'Due: ${_formatDate(assessment.dueDate!)}';

    return Card(
      color: SylazyTheme.cardGrey,
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _editAssessment(index),
        onLongPress: () => _deleteAssessment(assessment),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tick if graded + name + "Click To Edit"
              Row(
                children: [
                  Icon(
                    isGraded ? Icons.check_box : Icons.check_box_outline_blank,
                    size: 20,
                    color: isGraded
                        ? SylazyTheme.lavenderAccent
                        : SylazyTheme.greyText,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      assessment.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Text(
                    'Tap to edit | Long press to delete',
                    style: TextStyle(color: SylazyTheme.greyText, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Weight: ${_trim(assessment.weight)}% | $dueText',
                style: const TextStyle(color: SylazyTheme.greyText),
              ),
              const SizedBox(height: 4),
              // Score on the left, percentage on the right
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isGraded
                        ? 'Score: ${_trim(assessment.grade!)} / 100'
                        : 'Score: - / 100',
                    style: const TextStyle(color: SylazyTheme.greyText),
                  ),
                  Text(
                    isGraded
                        ? '${assessment.grade!.toStringAsFixed(1)}%'
                        : 'Pending',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isGraded
                          ? SylazyTheme.lavenderAccent
                          : SylazyTheme.greyText,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
