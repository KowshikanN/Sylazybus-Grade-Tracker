import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart'; // for DatabaseException

import '../../services/database_service.dart';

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

    final code = _codeController.text.trim().toUpperCase();

    try {
      await DatabaseService.instance.addCourse(
        _titleController.text.trim(),
        code,
        _semesterController.text.trim().toUpperCase(),
      );
    } on DatabaseException catch (e) {
      // Course code is UNIQUE in the DB, so duplicates throw
      if (!mounted) return;
      final msg = e.isUniqueConstraintError()
          ? '$code already exists'
          : 'Could not save course';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      return;
    }

    if (!mounted) return;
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
    // Tell the grade tracker a course was added so it reloads
    Navigator.pop(context, true);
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
              decoration: const InputDecoration(labelText: 'Title'),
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
