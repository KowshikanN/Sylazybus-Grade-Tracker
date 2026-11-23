import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
// import '../../data_models/course.dart';
import '../../data_models/course_model.dart';
import '../../services/syllabus_parser.dart';
import '../../services/database_service.dart';
import 'syllabus_review_screen.dart';

// Used for reading and writing any of the scanned course outlines
abstract class CourseRepository {
  Future<List<Course>> getAllCourses();
  Future<void> saveCourse(Course course);
  Future<void> deleteCourse(String code);
}

// SQLite integration
class SqliteCourseRepository implements CourseRepository {
  final DatabaseService _db = DatabaseService.instance;

  // Gets all of the saved courses with their assessments
  @override
  Future<List<Course>> getAllCourses() async {
    return await _db.getCourses();
  }

  // Wil save a reviewed course and all of its deliverables under it
  @override
  Future<void> saveCourse(Course course) async {
    // Removes any existing course with the same code
    await _db.deleteCourse(course.code);

    //Adds the parent course into the courses table
    await _db.addCourse(course.name, course.code, course.semester);

    // Loops through all of the assessments and adds them to the assesment table
    for (final a in course.assessments) {
      await _db.addAssessment(
        a.name,
        course.code,
        a.dueDate,
        a.grade,
        a.weight,
      );
    }
  }

  //Deetes courses by their course code
  @override
  Future<void> deleteCourse(String code) async {
    await _db.deleteCourse(code);
  }
}

// // A temp course repository that will be used until SQLite compelted and added
// class MockCourseRepository implements CourseRepository {
//   static final MockCourseRepository _instance = MockCourseRepository._();
//   factory MockCourseRepository() => _instance;
//   MockCourseRepository._();

//   final List<Course> _coursesStorage = [];

//   @override
//   Future<List<Course>> getAllCourses() async =>
//       List.unmodifiable(_coursesStorage);

//   @override
//   Future<void> saveCourse(Course course) async {
//     final existingIndex = _coursesStorage.indexWhere(
//       (c) => c.code == course.code,
//     );
//     if (existingIndex != -1) {
//       _coursesStorage[existingIndex] = course;
//     } else {
//       _coursesStorage.add(course);
//     }
//   }

//   @override
//   Future<void> deleteCourse(String code) async {
//     _coursesStorage.removeWhere((c) => c.code == code);
//   }
// }

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  // Changed from MockCourseRepository() to SqliteCourseRepository();
  final CourseRepository _repo = SqliteCourseRepository();
  final ImagePicker _picker = ImagePicker();
  final SyllabusParser _parser = SyllabusParser();

  bool _isProcessing = false;
  String _currentLoadingStatus = '';

  @override
  void dispose() {
    _parser.dispose();
    super.dispose();
  }

  // Will open the review screen and then refreshes the course list if the user saves anything themsleves
  Future<void> _navigateToReview(Course parsedCourse) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            SyllabusReviewScreen(course: parsedCourse, repository: _repo),
      ),
    );

    if (saved == true && mounted) {
      setState(() {});
    }
  }

  // A handler that takes care of the parsing, the loading feedback, and error handling for each section
  Future<void> _processSyllabusSource({
    required String status,
    required Future<File?> Function() sourcePicker,
    required Future<Course> Function(File) parserTask,
  }) async {
    try {
      final file = await sourcePicker();
      if (file == null) return;

      setState(() {
        _isProcessing = true;
        _currentLoadingStatus = status;
      });

      final extractedCourse = await parserTask(file);

      if (mounted) {
        setState(() => _isProcessing = false);
        _navigateToReview(extractedCourse);
      }
    } catch (err) {
      if (mounted) {
        setState(() => _isProcessing = false);
        _showNotification('Failed to process document: $err');
      }
    }
  }

  // Takes care of the camera capture, set to 1080p to make sure ML Kit OCR is fast
  Future<void> _captureFromCamera() async {
    await _processSyllabusSource(
      status: 'Extracting text from camera capture...',
      sourcePicker: () async {
        final photo = await _picker.pickImage(
          source: ImageSource.camera,
          maxWidth: 1920,
          maxHeight: 1080,
        );
        return photo != null ? File(photo.path) : null;
      },
      parserTask: (file) => _parser.parseImage(file),
    );
  }

  // Takes care of the gallery photo picker, it handles the compressed mobile screenshots of outline
  Future<void> _pickFromGallery() async {
    await _processSyllabusSource(
      status: 'Analyzing syllabus photo...',
      sourcePicker: () async {
        final image = await _picker.pickImage(source: ImageSource.gallery);
        return image != null ? File(image.path) : null;
      },
      parserTask: (file) => _parser.parseImage(file),
    );
  }

  // Takes care of the file picker, it will open multi-page course outlines in the format of a .pdf
  Future<void> _pickPdfDocument() async {
    await _processSyllabusSource(
      status: 'Rendering PDF pages & extracting text...',
      sourcePicker: () async {
        const pdfFilter = XTypeGroup(
          label: 'PDF Documents',
          extensions: ['pdf'],
        );
        final file = await openFile(acceptedTypeGroups: [pdfFilter]);
        return file != null ? File(file.path) : null;
      },
      parserTask: (file) => _parser.parsePdf(file),
    );
  }

  void _showNotification(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // An indicator that shows the user that the file is being processed
          if (_isProcessing) ...[
            LinearProgressIndicator(color: theme.colorScheme.primary),
            const SizedBox(height: 10),
            Text(
              _currentLoadingStatus,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
          ],

          // Camera activated actions
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _isProcessing ? null : _captureFromCamera,
            icon: const Icon(Icons.camera_alt),
            label: const Text('Take Photo'),
          ),
          const SizedBox(height: 10),

          // Gallery & PDF activated actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _isProcessing ? null : _pickFromGallery,
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Upload Image'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: _isProcessing ? null : _pickPdfDocument,
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('Upload PDF'),
                ),
              ),
            ],
          ),
          const Divider(height: 32),

          // Header for the course libary
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Imported Courses',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // The Ui for the course list
          Expanded(
            child: FutureBuilder<List<Course>>(
              future: _repo.getAllCourses(),
              builder: (context, snapshot) {
                final courseList = snapshot.data ?? [];

                if (courseList.isEmpty) {
                  return const Center(
                    child: Text(
                      'No courses scanned yet.',
                      style: TextStyle(color: Colors.white54),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: courseList.length,
                  itemBuilder: (context, index) {
                    final item = courseList[index];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.school, color: Colors.blue),
                        title: Text(
                          item.code.isNotEmpty && item.name.isNotEmpty
                              ? '${item.code}: ${item.name}'
                              : (item.code.isNotEmpty
                                    ? item.code
                                    : (item.name.isNotEmpty
                                          ? item.name
                                          : 'Untitled Course')),
                        ),
                        subtitle: Text(
                          '${item.assessments.length} assessments imported',
                        ),
                        trailing: const Icon(
                          Icons.check_circle,
                          color: Colors.green,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
