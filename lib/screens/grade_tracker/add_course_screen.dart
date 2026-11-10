import 'package:flutter/material.dart';

import '../../data_models/course.dart';

class AddCourseScreen extends StatefulWidget {
  const AddCourseScreen({super.key});

  @override
  State<AddCourseScreen> createState() => _AddCourseScreenState();
}

class _AddCourseScreenState extends State<AddCourseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _codeController = TextEditingController();
  final _semesterController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _codeController.dispose();
    _semesterController.dispose();
    super.dispose();
  }

  // Shared check: field can't be empty
  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) return 'Required';
    return null;
  }

  Future<void> _confirm() async {
    // Runs every field's validator; stops if any fail
    if (!_formKey.currentState!.validate()) return;

    final course = Course(
      code: _codeController.text.trim().toUpperCase(),
      name: _titleController.text.trim(),
      semester: _semesterController.text.trim().toUpperCase(),
      assessments: [],
    );

    // "Course Created!" message, waits until user taps Continue
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add A Course'),
        content: const Text('Course Created!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    if (!mounted) return;
    // Close this page and send the new course back to the main page
    Navigator.pop(context, course);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add A Course')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'Database Systems & Concepts',
              ),
              validator: _required,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _codeController,
              decoration: const InputDecoration(
                labelText: 'Course ID',
                hintText: 'CIS*3530',
              ),
              validator: _required,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _semesterController,
              decoration: const InputDecoration(
                labelText: 'Semester (optional)',
                hintText: 'F26',
              ),
            ),
            const SizedBox(height: 32),
            FilledButton(onPressed: _confirm, child: const Text('Confirm')),
          ],
        ),
      ),
    );
  }
}
